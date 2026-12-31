import 'package:material_ui/material_ui.dart';

import '../core/app_strings.dart';
import '../core/storage_keys.dart';
import '../models/appointment.dart';
import '../models/care_guide.dart';
import '../models/daily_check_in.dart';
import '../models/dose_log.dart';
import '../models/emergency_contact.dart';
import '../models/government_scheme.dart';
import '../models/medication.dart';
import '../models/senior_profile.dart';
import '../services/local_storage_service.dart';
import '../services/repositories.dart';
import '../services/seed_data_service.dart';
import '../services/senior_hub_database.dart';
import '../services/supabase_auth_service.dart';
import '../utils/date_formatters.dart';
import '../utils/validators.dart';

class ScheduledDoseItem {
  const ScheduledDoseItem({
    required this.medication,
    required this.dateKey,
    required this.scheduledTime,
    this.log,
  });

  final Medication medication;
  final String dateKey;
  final String scheduledTime;
  final DoseLog? log;

  bool get isTaken => log?.status == DoseStatus.taken;
  bool get isSkipped => log?.status == DoseStatus.skipped;
  bool get isPending => log == null;
}

class SeniorHubController extends ChangeNotifier {
  SeniorHubController({
    required LocalStorageService storage,
    SeniorHubDatabase? database,
    SupabaseAuthService? authService,
    ProfileRepository? profileRepo,
    MedicationRepository? medicationRepo,
    AppointmentRepository? appointmentRepo,
    CheckInRepository? checkInRepo,
    ContactRepository? contactRepo,
    GuideRepository? guideRepo,
    SchemeRepository? schemeRepo,
  })  : _storage = storage,
        // ignore: prefer_initializing_formals
        _database = database,
        _authService = authService ?? SupabaseAuthService(),
        _profileRepo = profileRepo ?? LocalProfileRepository(storage),
        _medicationRepo = medicationRepo ?? LocalMedicationRepository(storage),
        _appointmentRepo = appointmentRepo ?? LocalAppointmentRepository(storage),
        _checkInRepo = checkInRepo ?? LocalCheckInRepository(storage),
        _contactRepo = contactRepo ?? LocalContactRepository(storage),
        _guideRepo = guideRepo ?? const StaticGuideRepository(),
        _schemeRepo = schemeRepo ?? LocalSchemeRepository(storage) {
    _profile = SeniorProfile.initial();
    _guides = _guideRepo.load();
    _schemes = _schemeRepo.load();
  }

  final LocalStorageService _storage;
  final SeniorHubDatabase? _database;
  final SupabaseAuthService _authService;
  final ProfileRepository _profileRepo;
  final MedicationRepository _medicationRepo;
  final AppointmentRepository _appointmentRepo;
  final CheckInRepository _checkInRepo;
  final ContactRepository _contactRepo;
  final GuideRepository _guideRepo;
  final SchemeRepository _schemeRepo;

  late SeniorProfile _profile;
  List<Medication> _medications = [];
  List<DoseLog> _doseLogs = [];
  List<Appointment> _appointments = [];
  List<DailyCheckIn> _checkIns = [];
  List<EmergencyContact> _contacts = [];
  List<CareGuide> _guides = [];
  List<GovernmentScheme> _schemes = [];
  List<String>? _cachedRequiredDocKeys;
  Set<String> _favouriteSchemeIds = {};
  Set<String> _completedDocKeys = {};
  bool _caregiverUnlocked = false;
  int _idCounter = 100;

  SeniorProfile get profile => _profile;
  List<Medication> get medications => List.unmodifiable(_medications);
  List<Medication> get activeMedications => _medications.where((m) => m.isActive).toList();
  List<DoseLog> get doseLogs => List.unmodifiable(_doseLogs);
  List<Appointment> get appointments => List.unmodifiable(_appointments);
  List<DailyCheckIn> get checkIns => List.unmodifiable(_checkIns);
  List<EmergencyContact> get contacts => List.unmodifiable(_contacts);
  List<CareGuide> get guides => List.unmodifiable(_guides);
  List<GovernmentScheme> get schemes => List.unmodifiable(_schemes);
  List<String> get favouriteSchemeIds => List.unmodifiable(_favouriteSchemeIds);
  List<GovernmentScheme> get favouriteSchemes =>
      _schemes.where((s) => _favouriteSchemeIds.contains(s.id)).toList();

  bool isFavouriteScheme(String schemeId) => _favouriteSchemeIds.contains(schemeId);

  Set<String> get completedDocKeys => Set.unmodifiable(_completedDocKeys);

  List<String> get allRequiredDocumentKeys {
    final cached = _cachedRequiredDocKeys;
    if (cached != null) return cached;
    final seen = <String>{};
    final ordered = <String>[];
    for (final scheme in _schemes) {
      for (final doc in scheme.requiredDocuments) {
        if (seen.add(doc)) ordered.add(doc);
      }
    }
    _cachedRequiredDocKeys = List.unmodifiable(ordered);
    return _cachedRequiredDocKeys!;
  }

  bool isDocumentCompleted(String docKey) => _completedDocKeys.contains(docKey);

  int get completedDocumentsCount =>
      allRequiredDocumentKeys.where((doc) => _completedDocKeys.contains(doc)).length;

  int schemesRequiringDocument(String docKey) =>
      _schemes.where((s) => s.requiredDocuments.contains(docKey)).length;

  (int completed, int total) schemeDocumentProgress(GovernmentScheme scheme) {
    final total = scheme.requiredDocuments.length;
    final completed = scheme.requiredDocuments.where(_completedDocKeys.contains).length;
    return (completed, total);
  }

  bool get isCaregiverUnlocked => !_profile.hasCaregiverPin || _caregiverUnlocked;

  ThemeMode get themeMode {
    switch (_profile.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String get languageCode => _profile.languageCode;
  bool get isTamil => languageCode == 'ta';
  AppStrings get strings => AppStrings.of(languageCode);

  double get textScale => _profile.textScale;
  bool get highContrast => _profile.highContrast;
  SupabaseAuthService get authService => _authService;
  bool get isCloudSignedIn => _authService.isSignedIn;
  String? get cloudUserEmail => _authService.userEmail;

  Future<void> signOutCloud() async {
    await _authService.signOut();
    notifyListeners();
  }

  Future<void> syncFromCloud() async {
    if (!_authService.isSignedIn) return;
    try {
      final remoteFavs = await _authService.fetchFavouriteSchemeIds();
      if (remoteFavs.isNotEmpty) {
        _favouriteSchemeIds = remoteFavs.toSet();
        await _schemeRepo.saveFavouriteIds(_favouriteSchemeIds.toList());
        final db = _database;
        if (db != null) {
          await db.clearFavourites();
          for (final id in _favouriteSchemeIds) {
            await db.setFavourite(id, true);
          }
        }
      }
      final remoteDocs = await _authService.fetchCompletedDocuments();
      if (remoteDocs.isNotEmpty) {
        _completedDocKeys = {..._completedDocKeys, ...remoteDocs};
        await _schemeRepo.saveCompletedDocuments(_completedDocKeys.toList());
        final db = _database;
        if (db != null) {
          for (final key in remoteDocs) {
            await db.setDocumentCompleted(key, true);
          }
        }
      }
      notifyListeners();
    } catch (_) {
      // Offline-first: keep local SQLite state intact if cloud sync fails.
    }
  }

  EmergencyContact? get primaryContact {
    if (_contacts.isEmpty) return null;
    for (final c in _contacts) {
      if (c.isPrimary) return c;
    }
    return _contacts.first;
  }

  List<ScheduledDoseItem> dosesForDate(DateTime date) {
    final key = DateFormatters.dateKey(date);
    final items = <ScheduledDoseItem>[];
    for (final med in activeMedications) {
      for (final time in med.scheduledTimes) {
        DoseLog? match;
        for (final log in _doseLogs) {
          if (log.medicationId == med.id && log.dateKey == key && log.scheduledTime == time) {
            match = log;
            break;
          }
        }
        items.add(ScheduledDoseItem(
          medication: med,
          dateKey: key,
          scheduledTime: time,
          log: match,
        ));
      }
    }
    items.sort((a, b) {
      final cmp = DateFormatters.compareTimes(a.scheduledTime, b.scheduledTime);
      if (cmp != 0) return cmp;
      return a.medication.name.compareTo(b.medication.name);
    });
    return items;
  }

  List<ScheduledDoseItem> get todayDoses => dosesForDate(DateTime.now());

  ScheduledDoseItem? get nextPendingDose {
    for (final item in todayDoses) {
      if (item.isPending) return item;
    }
    return null;
  }

  int get todayTakenCount => todayDoses.where((d) => d.isTaken).length;

  List<Appointment> get upcomingAppointments {
    final list = _appointments
        .where((a) => a.status == AppointmentStatus.scheduled)
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return list;
  }

  List<Appointment> get pastAppointments {
    final list = _appointments
        .where((a) => a.status != AppointmentStatus.scheduled)
        .toList()
      ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    return list;
  }

  Appointment? get nextAppointment => upcomingAppointments.isEmpty ? null : upcomingAppointments.first;

  DailyCheckIn? get todayCheckIn {
    final key = DateFormatters.dateKey(DateTime.now());
    for (final entry in _checkIns) {
      if (entry.dateKey == key) return entry;
    }
    return null;
  }

  List<DailyCheckIn> get recentCheckIns {
    final list = List<DailyCheckIn>.from(_checkIns)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  String _nextId(String prefix) {
    _idCounter += 1;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  Future<void> initialize() async {
    final isSeeded = _storage.getBool(StorageKeys.seeded);
    if (!isSeeded) {
      await _seedDefaults();
      return;
    }
    _profile = _profileRepo.load();
    _medications = _medicationRepo.loadMedications();
    _doseLogs = _medicationRepo.loadDoseLogs();
    _appointments = _appointmentRepo.load();
    _checkIns = _checkInRepo.load();
    _contacts = _contactRepo.load()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final db = _database;
    if (db != null) {
      await _loadFromDatabase(db);
    } else {
      _favouriteSchemeIds = _schemeRepo.loadFavouriteIds().toSet();
      _completedDocKeys = _schemeRepo.loadCompletedDocuments().toSet();
    }
    notifyListeners();
  }

  Future<void> _loadFromDatabase(SeniorHubDatabase db) async {
    final cachedSchemes = await db.getCachedSchemes();
    if (cachedSchemes.isEmpty) {
      _schemes = SeedDataService.schemes();
      await db.cacheSchemes(_schemes);
    } else {
      _schemes = cachedSchemes;
    }
    _cachedRequiredDocKeys = null;

    _favouriteSchemeIds = (await db.getFavouriteIds()).toSet();
    _completedDocKeys = await db.getCompletedDocuments();

    // Restore language and accessibility preferences from SQLite.
    final lang = await db.getPreference(DbPrefKeys.languageCode);
    final theme = await db.getPreference(DbPrefKeys.themeMode);
    final scaleStr = await db.getPreference(DbPrefKeys.textScale);
    final contrastStr = await db.getPreference(DbPrefKeys.highContrast);

    _profile = _profile.copyWith(
      languageCode: lang ?? _profile.languageCode,
      themeMode: theme ?? _profile.themeMode,
      textScale: double.tryParse(scaleStr ?? '') ?? _profile.textScale,
      highContrast: contrastStr != null ? contrastStr == 'true' : _profile.highContrast,
    );
  }

  Future<void> _seedDefaults() async {
    final now = DateTime.now();
    _profile = SeedDataService.profile();
    _medications = SeedDataService.medications(now);
    _doseLogs = SeedDataService.doseLogs(now);
    _appointments = SeedDataService.appointments(now);
    _checkIns = SeedDataService.checkIns(now);
    _contacts = SeedDataService.contacts();
    _schemes = SeedDataService.schemes();
    _cachedRequiredDocKeys = null;
    _favouriteSchemeIds = {};
    _completedDocKeys = {};
    _caregiverUnlocked = false;

    await _profileRepo.save(_profile);
    await _medicationRepo.saveMedications(_medications);
    await _medicationRepo.saveDoseLogs(_doseLogs);
    await _appointmentRepo.save(_appointments);
    await _checkInRepo.save(_checkIns);
    await _contactRepo.save(_contacts);
    await _schemeRepo.saveFavouriteIds([]);
    await _schemeRepo.saveCompletedDocuments([]);

    final db = _database;
    if (db != null) {
      await db.cacheSchemes(_schemes);
      await db.clearFavourites();
      await db.clearCompletedDocuments();
      await db.setPreference(DbPrefKeys.languageCode, _profile.languageCode);
      await db.setPreference(DbPrefKeys.themeMode, _profile.themeMode);
      await db.setPreference(DbPrefKeys.textScale, _profile.textScale.toString());
      await db.setPreference(DbPrefKeys.highContrast, _profile.highContrast.toString());
    }

    await _storage.setBool(StorageKeys.seeded, true);
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    await _seedDefaults();
  }

  // --- Profile & Settings ---

  Future<void> updateProfile(SeniorProfile updated) async {
    _profile = updated.copyWith(updatedAt: DateTime.now());
    await _profileRepo.save(_profile);
    notifyListeners();
  }

  Future<void> _syncPreferencesToCloud() async {
    if (!_authService.isSignedIn) return;
    try {
      await _authService.syncPreferences(
        languageCode: _profile.languageCode,
        themeMode: _profile.themeMode,
        textScale: _profile.textScale,
        highContrast: _profile.highContrast,
      );
    } catch (_) {
      // Offline-first: keep local SQLite preferences intact if cloud sync fails.
    }
  }

  Future<void> setThemeMode(String mode) async {
    await _database?.setPreference(DbPrefKeys.themeMode, mode);
    await updateProfile(_profile.copyWith(themeMode: mode));
    await _syncPreferencesToCloud();
  }

  Future<void> setLanguageCode(String code) async {
    final normalized = code == 'ta' ? 'ta' : 'en';
    await _database?.setPreference(DbPrefKeys.languageCode, normalized);
    await updateProfile(_profile.copyWith(languageCode: normalized));
    await _syncPreferencesToCloud();
  }

  Future<void> setTextScale(double scale) async {
    final clamped = double.parse(scale.clamp(1.0, 1.5).toStringAsFixed(2));
    await _database?.setPreference(DbPrefKeys.textScale, clamped.toString());
    await updateProfile(_profile.copyWith(textScale: clamped));
    await _syncPreferencesToCloud();
  }

  Future<void> setHighContrast(bool enabled) async {
    await _database?.setPreference(DbPrefKeys.highContrast, enabled.toString());
    await updateProfile(_profile.copyWith(highContrast: enabled));
    await _syncPreferencesToCloud();
  }

  Future<void> setCaregiverPin(String pin) async {
    _caregiverUnlocked = false;
    await updateProfile(_profile.copyWith(caregiverPinHash: Validators.hashPin(pin)));
  }

  Future<void> clearCaregiverPin() async {
    _caregiverUnlocked = false;
    await updateProfile(_profile.copyWith(clearCaregiverPin: true));
  }

  bool unlockCaregiverMode(String pin) {
    if (!_profile.hasCaregiverPin) return true;
    final matches = _profile.caregiverPinHash == Validators.hashPin(pin.trim());
    if (matches) {
      _caregiverUnlocked = true;
      notifyListeners();
    }
    return matches;
  }

  void lockCaregiverMode() {
    _caregiverUnlocked = false;
    notifyListeners();
  }

  // --- Medications & Dose Logs ---

  Medication? findMedication(String id) {
    for (final med in _medications) {
      if (med.id == id) return med;
    }
    return null;
  }

  Future<void> saveMedication(Medication medication) async {
    final index = _medications.indexWhere((m) => m.id == medication.id);
    final normalizedTimes = List<String>.from(medication.scheduledTimes)..sort();
    final cleaned = medication.copyWith(scheduledTimes: normalizedTimes);
    if (index >= 0) {
      _medications = List<Medication>.from(_medications)..[index] = cleaned;
    } else {
      _medications = [..._medications, cleaned];
    }
    await _medicationRepo.saveMedications(_medications);
    notifyListeners();
  }

  Future<Medication> createMedication({
    required String name,
    required String dosage,
    required String instructions,
    required String frequency,
    required List<String> scheduledTimes,
    required int remainingQuantity,
    bool isActive = true,
  }) async {
    final med = Medication(
      id: _nextId('med'),
      profileId: _profile.id,
      name: name.trim(),
      dosage: dosage.trim(),
      instructions: instructions.trim(),
      frequency: frequency,
      scheduledTimes: List<String>.from(scheduledTimes)..sort(),
      remainingQuantity: remainingQuantity,
      isActive: isActive,
      createdAt: DateTime.now(),
    );
    await saveMedication(med);
    return med;
  }

  Future<void> deleteMedication(String id) async {
    _medications = _medications.where((m) => m.id != id).toList();
    _doseLogs = _doseLogs.where((l) => l.medicationId != id).toList();
    await _medicationRepo.saveMedications(_medications);
    await _medicationRepo.saveDoseLogs(_doseLogs);
    notifyListeners();
  }

  Future<void> logDose({
    required Medication medication,
    required String dateKey,
    required String scheduledTime,
    required DoseStatus status,
    String note = '',
  }) async {
    final existingIdx = _doseLogs.indexWhere(
      (l) => l.medicationId == medication.id && l.dateKey == dateKey && l.scheduledTime == scheduledTime,
    );
    final previousStatus = existingIdx >= 0 ? _doseLogs[existingIdx].status : null;

    if (existingIdx >= 0) {
      final updated = _doseLogs[existingIdx].copyWith(
        status: status,
        loggedAt: DateTime.now(),
        note: note,
      );
      _doseLogs = List<DoseLog>.from(_doseLogs)..[existingIdx] = updated;
    } else {
      final entry = DoseLog(
        id: _nextId('log'),
        medicationId: medication.id,
        dateKey: dateKey,
        scheduledTime: scheduledTime,
        status: status,
        loggedAt: DateTime.now(),
        note: note,
      );
      _doseLogs = [entry, ..._doseLogs];
    }

    // Adjust remaining quantity only when transitioning into/out of Taken.
    var qtyDelta = 0;
    if (previousStatus != DoseStatus.taken && status == DoseStatus.taken) {
      qtyDelta = -1;
    } else if (previousStatus == DoseStatus.taken && status != DoseStatus.taken) {
      qtyDelta = 1;
    }
    if (qtyDelta != 0) {
      final medIdx = _medications.indexWhere((m) => m.id == medication.id);
      if (medIdx >= 0) {
        final nextQty = (_medications[medIdx].remainingQuantity + qtyDelta).clamp(0, 9999);
        _medications = List<Medication>.from(_medications)
          ..[medIdx] = _medications[medIdx].copyWith(remainingQuantity: nextQty);
        await _medicationRepo.saveMedications(_medications);
      }
    }

    await _medicationRepo.saveDoseLogs(_doseLogs);
    notifyListeners();
  }

  Future<void> clearDoseLog({
    required Medication medication,
    required String dateKey,
    required String scheduledTime,
  }) async {
    final idx = _doseLogs.indexWhere(
      (l) => l.medicationId == medication.id && l.dateKey == dateKey && l.scheduledTime == scheduledTime,
    );
    if (idx < 0) return;
    final removed = _doseLogs[idx];
    _doseLogs = List<DoseLog>.from(_doseLogs)..removeAt(idx);
    if (removed.status == DoseStatus.taken) {
      final medIdx = _medications.indexWhere((m) => m.id == medication.id);
      if (medIdx >= 0) {
        _medications = List<Medication>.from(_medications)
          ..[medIdx] = _medications[medIdx].copyWith(
            remainingQuantity: _medications[medIdx].remainingQuantity + 1,
          );
        await _medicationRepo.saveMedications(_medications);
      }
    }
    await _medicationRepo.saveDoseLogs(_doseLogs);
    notifyListeners();
  }

  // --- Appointments ---

  Future<void> saveAppointment(Appointment appointment) async {
    final idx = _appointments.indexWhere((a) => a.id == appointment.id);
    if (idx >= 0) {
      _appointments = List<Appointment>.from(_appointments)..[idx] = appointment;
    } else {
      _appointments = [..._appointments, appointment];
    }
    await _appointmentRepo.save(_appointments);
    notifyListeners();
  }

  Future<Appointment> createAppointment({
    required String title,
    required String providerName,
    required String location,
    required DateTime scheduledAt,
    required String notes,
  }) async {
    final appt = Appointment(
      id: _nextId('appt'),
      profileId: _profile.id,
      title: title.trim(),
      providerName: providerName.trim(),
      location: location.trim(),
      scheduledAt: scheduledAt,
      notes: notes.trim(),
      status: AppointmentStatus.scheduled,
    );
    await saveAppointment(appt);
    return appt;
  }

  Future<void> updateAppointmentStatus(String id, AppointmentStatus status) async {
    final idx = _appointments.indexWhere((a) => a.id == id);
    if (idx < 0) return;
    _appointments = List<Appointment>.from(_appointments)
      ..[idx] = _appointments[idx].copyWith(status: status);
    await _appointmentRepo.save(_appointments);
    notifyListeners();
  }

  Future<void> deleteAppointment(String id) async {
    _appointments = _appointments.where((a) => a.id != id).toList();
    await _appointmentRepo.save(_appointments);
    notifyListeners();
  }

  // --- Daily Check-Ins ---

  Future<void> saveCheckIn({
    required MoodLevel moodLevel,
    int? systolicBp,
    int? diastolicBp,
    double? bloodSugar,
    double? weightKg,
    String notes = '',
    DateTime? forDate,
  }) async {
    final date = forDate ?? DateTime.now();
    final key = DateFormatters.dateKey(date);
    final entry = DailyCheckIn(
      id: _nextId('ci'),
      profileId: _profile.id,
      dateKey: key,
      moodLevel: moodLevel,
      systolicBp: systolicBp,
      diastolicBp: diastolicBp,
      bloodSugar: bloodSugar,
      weightKg: weightKg,
      notes: notes.trim(),
      createdAt: date,
    );
    final idx = _checkIns.indexWhere((c) => c.dateKey == key);
    if (idx >= 0) {
      _checkIns = List<DailyCheckIn>.from(_checkIns)..[idx] = entry;
    } else {
      _checkIns = [entry, ..._checkIns];
    }
    await _checkInRepo.save(_checkIns);
    notifyListeners();
  }

  // --- Emergency Contacts ---

  Future<void> saveContact(EmergencyContact contact) async {
    var list = List<EmergencyContact>.from(_contacts);
    if (contact.isPrimary) {
      list = list.map((c) => c.id == contact.id ? c : c.copyWith(isPrimary: false)).toList();
    }
    final idx = list.indexWhere((c) => c.id == contact.id);
    if (idx >= 0) {
      list[idx] = contact;
    } else {
      list.add(contact.copyWith(sortOrder: list.length));
    }
    list.sort((a, b) {
      if (a.isPrimary != b.isPrimary) return a.isPrimary ? -1 : 1;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    _contacts = list;
    await _contactRepo.save(_contacts);
    notifyListeners();
  }

  Future<EmergencyContact> createContact({
    required String name,
    required String relationship,
    required String phoneNumber,
    required bool isPrimary,
  }) async {
    final contact = EmergencyContact(
      id: _nextId('con'),
      profileId: _profile.id,
      name: name.trim(),
      relationship: relationship.trim(),
      phoneNumber: phoneNumber.trim(),
      isPrimary: isPrimary,
      sortOrder: _contacts.length,
    );
    await saveContact(contact);
    return contact;
  }

  Future<void> deleteContact(String id) async {
    _contacts = _contacts.where((c) => c.id != id).toList();
    await _contactRepo.save(_contacts);
    notifyListeners();
  }

  // --- Government Schemes & Favourites ---

  Future<void> toggleFavouriteScheme(String schemeId) async {
    final next = Set<String>.from(_favouriteSchemeIds);
    final bool isNowFav;
    if (next.contains(schemeId)) {
      next.remove(schemeId);
      isNowFav = false;
    } else {
      next.add(schemeId);
      isNowFav = true;
    }
    _favouriteSchemeIds = next;
    await _database?.setFavourite(schemeId, isNowFav);
    await _schemeRepo.saveFavouriteIds(_favouriteSchemeIds.toList());
    try {
      await _authService.setFavourite(schemeId, isNowFav);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> clearAllFavourites() async {
    _favouriteSchemeIds = {};
    await _database?.clearFavourites();
    await _schemeRepo.saveFavouriteIds([]);
    try {
      await _authService.clearFavourites();
    } catch (_) {}
    notifyListeners();
  }

  Future<void> toggleDocumentCompleted(String docKey) async {
    final next = Set<String>.from(_completedDocKeys);
    final bool isNowCompleted;
    if (next.contains(docKey)) {
      next.remove(docKey);
      isNowCompleted = false;
    } else {
      next.add(docKey);
      isNowCompleted = true;
    }
    _completedDocKeys = next;
    await _database?.setDocumentCompleted(docKey, isNowCompleted);
    await _schemeRepo.saveCompletedDocuments(_completedDocKeys.toList());
    try {
      await _authService.setDocumentCompleted(docKey, isNowCompleted);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> resetCompletedDocuments() async {
    _completedDocKeys = {};
    await _database?.clearCompletedDocuments();
    await _schemeRepo.saveCompletedDocuments([]);
    try {
      await _authService.clearCompletedDocuments();
    } catch (_) {}
    notifyListeners();
  }
}
