import '../core/storage_keys.dart';
import '../models/appointment.dart';
import '../models/care_guide.dart';
import '../models/daily_check_in.dart';
import '../models/dose_log.dart';
import '../models/emergency_contact.dart';
import '../models/government_scheme.dart';
import '../models/medication.dart';
import '../models/senior_profile.dart';
import 'local_storage_service.dart';
import 'seed_data_service.dart';

abstract interface class ProfileRepository {
  SeniorProfile load();
  Future<void> save(SeniorProfile profile);
}

abstract interface class MedicationRepository {
  List<Medication> loadMedications();
  Future<void> saveMedications(List<Medication> items);
  List<DoseLog> loadDoseLogs();
  Future<void> saveDoseLogs(List<DoseLog> items);
}

abstract interface class AppointmentRepository {
  List<Appointment> load();
  Future<void> save(List<Appointment> items);
}

abstract interface class CheckInRepository {
  List<DailyCheckIn> load();
  Future<void> save(List<DailyCheckIn> items);
}

abstract interface class ContactRepository {
  List<EmergencyContact> load();
  Future<void> save(List<EmergencyContact> items);
}

abstract interface class GuideRepository {
  List<CareGuide> load();
}

abstract interface class SchemeRepository {
  List<GovernmentScheme> load();
  List<String> loadFavouriteIds();
  Future<void> saveFavouriteIds(List<String> ids);
  List<String> loadCompletedDocuments();
  Future<void> saveCompletedDocuments(List<String> keys);
}

class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository(this._storage);
  final LocalStorageService _storage;

  @override
  SeniorProfile load() {
    final map = _storage.readJsonMap(StorageKeys.profile);
    if (map == null) return SeniorProfile.initial();
    return SeniorProfile.fromJson(map);
  }

  @override
  Future<void> save(SeniorProfile profile) =>
      _storage.writeJsonMap(StorageKeys.profile, profile.toJson());
}

class LocalMedicationRepository implements MedicationRepository {
  LocalMedicationRepository(this._storage);
  final LocalStorageService _storage;

  @override
  List<Medication> loadMedications() =>
      _storage.readJsonList(StorageKeys.medications).map(Medication.fromJson).toList();

  @override
  Future<void> saveMedications(List<Medication> items) =>
      _storage.writeJsonList(StorageKeys.medications, items.map((e) => e.toJson()).toList());

  @override
  List<DoseLog> loadDoseLogs() =>
      _storage.readJsonList(StorageKeys.doseLogs).map(DoseLog.fromJson).toList();

  @override
  Future<void> saveDoseLogs(List<DoseLog> items) =>
      _storage.writeJsonList(StorageKeys.doseLogs, items.map((e) => e.toJson()).toList());
}

class LocalAppointmentRepository implements AppointmentRepository {
  LocalAppointmentRepository(this._storage);
  final LocalStorageService _storage;

  @override
  List<Appointment> load() =>
      _storage.readJsonList(StorageKeys.appointments).map(Appointment.fromJson).toList();

  @override
  Future<void> save(List<Appointment> items) =>
      _storage.writeJsonList(StorageKeys.appointments, items.map((e) => e.toJson()).toList());
}

class LocalCheckInRepository implements CheckInRepository {
  LocalCheckInRepository(this._storage);
  final LocalStorageService _storage;

  @override
  List<DailyCheckIn> load() =>
      _storage.readJsonList(StorageKeys.checkIns).map(DailyCheckIn.fromJson).toList();

  @override
  Future<void> save(List<DailyCheckIn> items) =>
      _storage.writeJsonList(StorageKeys.checkIns, items.map((e) => e.toJson()).toList());
}

class LocalContactRepository implements ContactRepository {
  LocalContactRepository(this._storage);
  final LocalStorageService _storage;

  @override
  List<EmergencyContact> load() =>
      _storage.readJsonList(StorageKeys.contacts).map(EmergencyContact.fromJson).toList();

  @override
  Future<void> save(List<EmergencyContact> items) =>
      _storage.writeJsonList(StorageKeys.contacts, items.map((e) => e.toJson()).toList());
}

class StaticGuideRepository implements GuideRepository {
  const StaticGuideRepository();

  @override
  List<CareGuide> load() => SeedDataService.guides();
}

class LocalSchemeRepository implements SchemeRepository {
  LocalSchemeRepository(this._storage);
  final LocalStorageService _storage;

  @override
  List<GovernmentScheme> load() => SeedDataService.schemes();

  @override
  List<String> loadFavouriteIds() => _storage.getStringList(StorageKeys.favouriteSchemes);

  @override
  Future<void> saveFavouriteIds(List<String> ids) =>
      _storage.setStringList(StorageKeys.favouriteSchemes, ids);

  @override
  List<String> loadCompletedDocuments() => _storage.getStringList(StorageKeys.completedDocuments);

  @override
  Future<void> saveCompletedDocuments(List<String> keys) =>
      _storage.setStringList(StorageKeys.completedDocuments, keys);
}
