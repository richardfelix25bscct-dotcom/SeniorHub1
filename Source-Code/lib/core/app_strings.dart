import '../models/government_scheme.dart';
import '../utils/eligibility_evaluator.dart';

class LocalizedSchemeContent {
  const LocalizedSchemeContent({
    required this.title,
    required this.provider,
    required this.summary,
    required this.benefits,
    required this.eligibilitySummary,
    required this.conditions,
    required this.requiredDocuments,
    required this.linkLabels,
  });

  final String title;
  final String provider;
  final String summary;
  final String benefits;
  final String eligibilitySummary;
  final List<String> conditions;
  final List<String> requiredDocuments;
  final List<String> linkLabels;
}

class AppStrings {
  const AppStrings._(this.languageCode);

  final String languageCode;
  bool get isTamil => languageCode == 'ta';

  static const AppStrings en = AppStrings._('en');
  static const AppStrings ta = AppStrings._('ta');

  static AppStrings of(String code) => code == 'ta' ? ta : en;

  // Navigation labels
  String get navHome => isTamil ? 'முகப்பு' : 'Home';
  String get navSchemes => isTamil ? 'திட்டங்கள்' : 'Schemes';
  String get navEligibility => isTamil ? 'தகுதி' : 'Eligibility';
  String get navDocuments => isTamil ? 'ஆவணங்கள்' : 'Documents';
  String get navFavourites => isTamil ? 'பிடித்தவை' : 'Favourites';
  String get settingsTooltip => isTamil ? 'அமைப்புகள் மற்றும் அணுகல்' : 'Settings & Accessibility';
  String get settingsShortTooltip => isTamil ? 'அமைப்புகள்' : 'Settings';

  // Common actions
  String get cancel => isTamil ? 'ரத்து செய்' : 'Cancel';
  String get confirm => isTamil ? 'உறுதிப்படுத்து' : 'Confirm';
  String get save => isTamil ? 'சேமி' : 'Save';
  String get clearFilters => isTamil ? 'வடிகட்டிகளை அழி' : 'Clear Filters';
  String get clearSearch => isTamil ? 'தேடலை அழி' : 'Clear search';
  String get all => isTamil ? 'அனைத்தும்' : 'All';
  String get copyLink => isTamil ? 'விண்ணப்ப இணைப்பை நகலெடு' : 'Copy application link';
  String get copyNumber => isTamil ? 'எண்ணை நகலெடு' : 'Copy number';
  String copiedLink(String label) => isTamil ? 'இணைப்பு நகலெடுக்கப்பட்டது: $label' : 'Copied link: $label';
  String copiedNumber(String number) => isTamil ? 'நகலெடுக்கப்பட்டது: $number' : 'Copied $number';

  // Greetings
  String greetingForHour(int hour) {
    if (isTamil) {
      if (hour < 12) return 'காலை வணக்கம்';
      if (hour < 17) return 'மதிய வணக்கம்';
      return 'மாலை வணக்கம்';
    }
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String welcomeUser(String name) => isTamil ? 'வணக்கம், $name' : 'Welcome, $name';

  // Home / Dashboard
  String get homeHeroEyebrow => isTamil ? 'சீனியர்ஹப்பிற்கு வரவேற்கிறோம்' : 'Welcome to SeniorHub';
  String get homeHeroTitle => isTamil ? 'மூத்த குடிமக்கள் நலத் திட்ட வழிகாட்டி' : 'Your guide to senior benefits';
  String get homeHeroSubtitle => isTamil
      ? 'அரசுத் திட்டங்களை அறிந்து, உங்கள் தகுதியைச் சரிபார்த்து, முக்கிய ஆவணங்களை ஒரே இடத்தில் தயாராக வையுங்கள்.'
      : 'Explore government schemes, check your eligibility, and keep important documents ready in one simple place.';
  String get exploreSchemes => isTamil ? 'திட்டங்களைப் பார்க்க' : 'Explore Schemes';
  String get quickNavigation => isTamil ? 'விரைவு வழிசெலுத்தல்' : 'Quick Navigation';
  String get cardGovSchemesTitle => isTamil ? 'அரசுத் திட்டங்கள்' : 'Government Schemes';
  String get cardGovSchemesSubtitle => isTamil
      ? 'ஓய்வூதியம், மருத்துவம் மற்றும் பயண சலுகைகளைப் பார்க்கவும்.'
      : 'Browse pension, healthcare, and concession programs.';
  String get cardEligibilityTitle => isTamil ? 'தகுதிச் சரிபார்ப்பு' : 'Eligibility Checker';
  String get cardEligibilitySubtitle => isTamil
      ? 'உங்கள் விவரங்களுக்குப் பொருந்தும் நலத் திட்டங்களை அறியுங்கள்.'
      : 'Find out which senior benefits match your profile.';
  String get cardDocumentsTitle => isTamil ? 'ஆவணங்கள்' : 'Documents';
  String get cardDocumentsSubtitle => isTamil
      ? 'அடையாள, வயது, முகவரி மற்றும் வங்கி ஆவணப் பட்டியல்.'
      : 'View checklists for ID, age, address, and bank proofs.';
  String get cardFavouritesTitle => isTamil ? 'பிடித்தவை' : 'Favourites';
  String get cardFavouritesSubtitle => isTamil
      ? 'பின்னர் பார்க்க சேமித்த திட்டங்களை விரைவாக அணுகுங்கள்.'
      : 'Quickly return to schemes you saved for later.';
  String get emergencyBannerTitle => isTamil ? 'அவசரம் & மருத்துவ அடையாளம்' : 'Emergency & Medical ID';
  String emergencyBannerPrimary(String name, String phone) =>
      isTamil ? 'முதன்மை: $name · $phone' : 'Primary: $name · $phone';
  String get emergencyBannerFallback =>
      isTamil ? 'அவசர எண்கள் மற்றும் மருத்துவ அடையாளத்தைக் காண' : 'View emergency numbers and Medical ID';

  // Emergency Sheet
  String get emergencyServices => isTamil ? 'அவசர சேவைகள்' : 'Emergency Services';
  String get emergencyImmediateHelp =>
      isTamil ? 'உடனடி அவசர உதவி' : 'Immediate emergency assistance';
  String get medicalIdCard => isTamil ? 'மருத்துவ அடையாள அட்டை' : 'Medical ID Card';
  String get fullNameLabel => isTamil ? 'முழுப் பெயர்' : 'Full Name';
  String get bloodTypeLabel => isTamil ? 'இரத்த வகை' : 'Blood Type';
  String get allergiesLabel => isTamil ? 'ஒவ்வாமைகள்' : 'Allergies';
  String get conditionsLabel => isTamil ? 'உடல்நலக் குறைபாடுகள்' : 'Conditions';
  String get physicianLabel => isTamil ? 'மருத்துவர்' : 'Physician';
  String get notSet => isTamil ? 'அமைக்கப்படவில்லை' : 'Not set';
  String get noneListed => isTamil ? 'குறிப்பிடப்படவில்லை' : 'None listed';
  String get dialerTip => isTamil
      ? 'குறிப்பு: எண்ணை நகலெடுத்து உங்கள் தொலைபேசி டயலரில் ஒட்ட நகல் ஐகானைத் தட்டவும்.'
      : 'Tip: Tap the copy icon to copy a phone number into your device dialer.';

  // Schemes Screen & Categories
  String get schemesTitle => isTamil ? 'அரசுத் திட்டங்கள்' : 'Government Schemes';
  String get searchSchemesHint => isTamil
      ? 'பெயர், முக்கிய சொல் அல்லது வகை மூலம் தேடுங்கள்'
      : 'Search by name, keyword, or category';
  String schemesCountLabel(int count) => isTamil
      ? '$count திட்டங்கள் காட்டப்படுகின்றன (மாதிரித் தகவல்)'
      : '$count ${count == 1 ? 'scheme' : 'schemes'} shown (sample data)';
  String get noMatchingSchemesTitle => isTamil ? 'பொருந்தும் திட்டங்கள் இல்லை' : 'No matching schemes';
  String get noMatchingSchemesSubtitle => isTamil
      ? 'வேறு சொல்லைத் தேடவும் அல்லது தேர்ந்தெடுத்த வகையை அழிக்கவும்.'
      : 'Try another keyword or clear the selected category.';
  String agePlus(int age) => isTamil ? 'வயது $age+' : 'Age $age+';
  String benefitPrefix(String text) => isTamil ? 'பலன்: $text' : 'Benefit: $text';
  String get saveToFavourites => isTamil ? 'பிடித்தவையில் சேமி' : 'Save to Favourites';
  String get removeFromFavourites => isTamil ? 'பிடித்தவையிலிருந்து நீக்கு' : 'Remove from Favourites';
  String get savedInFavourites => isTamil ? 'பிடித்தவையில் சேமிக்கப்பட்டது' : 'Saved in Favourites';

  String categoryLabel(SchemeCategory category) {
    if (isTamil) {
      return switch (category) {
        SchemeCategory.pension => 'ஓய்வூதியம்',
        SchemeCategory.healthcare => 'மருத்துவம்',
        SchemeCategory.travel => 'பயணம்',
        SchemeCategory.other => 'பிற பலன்கள்',
      };
    }
    return category.label;
  }

  // Scheme Details Screen
  String get schemeDetailsTitle => isTamil ? 'திட்ட விவரங்கள்' : 'Scheme Details';
  String departmentLabel(String dept) => isTamil ? 'துறை: $dept' : 'Department: $dept';
  String get descriptionHeading => isTamil ? 'விளக்கம்' : 'Description';
  String get benefitsHeading => isTamil ? 'பலன்கள்' : 'Benefits';
  String get eligibilityHeading => isTamil ? 'தகுதி' : 'Eligibility';
  String get conditionsHeading => isTamil ? 'நிபந்தனைகள்' : 'Conditions';
  String get requiredDocsHeading => isTamil ? 'தேவையான ஆவணங்கள்' : 'Required Documents';
  String get officialLinksHeading => isTamil ? 'அதிகாரப்பூர்வ விண்ணப்ப இணைப்புகள்' : 'Official Application Links';
  String get sampleLinksNote => isTamil
      ? 'ஆஃப்லைன் மாதிரிக்காக மாதிரி இணைப்புகள் காட்டப்படுகின்றன. வெளியீட்டிற்கு முன் சரிபார்க்கப்பட்ட அரசு இணைப்புகளைச் சேர்க்கவும்.'
      : 'Sample URLs shown for offline demo. Replace with verified official portal links before production release.';
  String get openDocumentsChecklist => isTamil ? 'ஆவணப் பட்டியலைத் திறக்கவும்' : 'Open Documents Checklist';

  // Eligibility Screen
  String get eligibilityTitle => isTamil ? 'தகுதி' : 'Eligibility';
  String get eligibilityEyebrow => isTamil ? 'விரைவுச் சரிபார்ப்பு' : 'Quick Screening';
  String get eligibilityHeroTitle =>
      isTamil ? 'உங்களுக்குப் பொருந்தும் திட்டங்களைக் கண்டறியுங்கள்' : 'Find schemes you may qualify for';
  String get eligibilityHeroSubtitle => isTamil
      ? 'வயது, குடியிருப்பு மற்றும் வருமான விவரங்களின் அடிப்படையில் தகுதிச் சரிபார்ப்பு உள்ளூரிலேயே இயங்கும்.'
      : 'Eligibility rules will evaluate age, residency, and income details locally.';
  String get browseSchemes => isTamil ? 'திட்டங்களைப் பார்க்க' : 'Browse Schemes';
  String get commonCriteria => isTamil ? 'பொதுவான தகுதிகள்' : 'Common Criteria';
  String get ageVerificationTitle => isTamil ? 'வயதுச் சான்று' : 'Age Verification';
  String get ageVerificationBody => isTamil
      ? 'பெரும்பாலான மூத்த குடிமக்கள் திட்டங்கள் 60 அல்லது 65 வயதிலிருந்து பொருந்தும்.'
      : 'Most senior programs apply starting at age 60 or 65.';
  String get residencyIdTitle => isTamil ? 'குடியிருப்பு & அடையாளம்' : 'Residency & ID';
  String get residencyIdBody => isTamil
      ? 'முகவரிச் சான்று மற்றும் அரசு அடையாள அட்டையை ஆவணப் பகுதியில் தயாராக வையுங்கள்.'
      : 'Keep proof of address and government-issued ID ready in Documents.';
  String get reviewDocuments => isTamil ? 'தேவையான ஆவணங்களைப் பார்க்க' : 'Review Required Documents';

  // Interactive Eligibility Checker
  String get eligibilityIntro => isTamil
      ? 'உங்கள் வயதை உள்ளிட்டு சில எளிய கேள்விகளுக்கு பதிலளித்து உங்களுக்குப் பொருந்தக்கூடிய திட்டங்களை அறியுங்கள்.'
      : 'Enter your age and answer a few simple questions to see schemes that may suit you.';
  String get ageQuestionLabel => isTamil ? 'உங்கள் வயது (ஆண்டுகளில்)' : 'Your age (in years)';
  String get ageHint => isTamil ? 'எ.கா., 65' : 'e.g., 65';
  String get ageValidationError => isTamil ? 'சரியான வயதை உள்ளிடவும் (0 - 120)' : 'Please enter a valid age (0 to 120)';
  String get incomeQuestionLabel => isTamil ? 'ஆண்டு வருமான நிலை' : 'Annual income level';
  String get incomeBelowLimit => isTamil ? 'வரம்பிற்குள் (குறைந்த வருமானம்)' : 'Within limit (Low)';
  String get incomeAboveLimit => isTamil ? 'வரம்பிற்கு மேல்' : 'Above limit';
  String get incomeUnsure => isTamil ? 'தெரியாது' : 'Not sure';
  String get govIdQuestion => isTamil ? 'செல்லுபடியாகும் அரசு அடையாள / வயதுச் சான்று உள்ளதா?' : 'Do you have valid government ID & age proof?';
  String get bankAccountQuestion => isTamil ? 'செயல்பாட்டில் உள்ள வங்கி கணக்கு உள்ளதா?' : 'Do you have an active bank account?';
  String get localResidentQuestion => isTamil ? 'நீங்கள் உள்ளூர் குடியிருப்பாளரா?' : 'Are you a local resident?';
  String get prescriptionQuestion => isTamil ? 'தற்போது மருத்துவரின் மருந்துச் சீட்டு உள்ளதா?' : 'Do you have a valid doctor prescription?';
  String get utilityHolderQuestion => isTamil ? 'மின்சார/நீர் இணைப்பு உங்கள் அல்லது துணைவர் பெயரில் உள்ளதா?' : 'Is the utility bill in your or spouse\'s name?';
  String get checkEligibilityButton => isTamil ? 'தகுதியைச் சரிபார்க்க' : 'Check Eligibility';
  String get resetFormButton => isTamil ? 'மீட்டமை' : 'Reset';
  String eligibilitySummaryCount(int matched, int total) => isTamil
      ? '$total திட்டங்களில் $matched திட்டங்கள் உங்களுக்குப் பொருந்தலாம்'
      : '$matched of $total schemes may suit you';
  String get suitableSchemesHeading => isTamil ? 'பொருந்தக்கூடிய திட்டங்கள்' : 'Potentially Suitable Schemes';
  String get otherSchemesHeading => isTamil ? 'கூடுதல் தகுதி தேவைப்படும் திட்டங்கள்' : 'May Need Extra Criteria';
  String get noSuitableTitle => isTamil ? 'நேரடி பொருத்தங்கள் எதுவும் இல்லை' : 'No exact matches found';
  String get noSuitableSubtitle => isTamil
      ? 'கீழே உள்ள ஒவ்வொரு திட்டத்திற்கும் தேவையான கூடுதல் தகுதிகளைப் பார்க்கவும்.'
      : 'Review the criteria listed below each scheme to see what may be needed.';
  String get eligibilityDisclaimer => isTamil
      ? 'இவை மாதிரி விதிகளின் அடிப்படையில் வழிகாட்டுதல் முடிவுகள் மட்டுமே. இறுதித் தகுதியை சம்பந்தப்பட்ட துறையிடம் உறுதிப்படுத்தவும்.'
      : 'Results are guidance only based on sample rules. Verify final eligibility with the issuing department.';
  String unmetPrefix(String reasons) => isTamil ? 'தேவைப்படும் தகுதி: $reasons' : 'Needs: $reasons';

  String criterionLabel(EligibilityCriterion criterion, int minAge) {
    if (isTamil) {
      return switch (criterion) {
        EligibilityCriterion.minAge => 'வயது $minAge+',
        EligibilityCriterion.govId => 'அரசு அடையாள & வயதுச் சான்று',
        EligibilityCriterion.lowIncome => 'குறைந்த வருமான வரம்பு',
        EligibilityCriterion.bankAccount => 'செயல்பாட்டில் உள்ள வங்கி கணக்கு',
        EligibilityCriterion.localResidency => 'உள்ளூர் குடியிருப்புச் சான்று',
        EligibilityCriterion.prescription => 'செல்லுபடியாகும் மருத்துவர் சீட்டு',
        EligibilityCriterion.utilityHolder => 'குடும்பப் பெயரில் உள்ள கட்டண இணைப்பு',
      };
    }
    return switch (criterion) {
      EligibilityCriterion.minAge => 'Age $minAge+',
      EligibilityCriterion.govId => 'Valid government ID & age proof',
      EligibilityCriterion.lowIncome => 'Income within scheme limit',
      EligibilityCriterion.bankAccount => 'Active bank account',
      EligibilityCriterion.localResidency => 'Local residency',
      EligibilityCriterion.prescription => 'Valid doctor prescription',
      EligibilityCriterion.utilityHolder => 'Utility bill in applicant/spouse name',
    };
  }

  // Documents Screen
  String get documentsTitle => isTamil ? 'ஆவணங்கள்' : 'Documents';
  String get documentsChecklistHeading => isTamil ? 'திட்ட விண்ணப்ப ஆவணப் பட்டியல்' : 'Scheme Application Checklist';
  String get checklistBadge => isTamil ? 'பட்டியல்' : 'Checklist';
  String get docsTabChecklist => isTamil ? 'ஆவணப் பட்டியல்' : 'By Document';
  String get docsTabByScheme => isTamil ? 'திட்ட வாரியாக' : 'By Scheme';
  String get docsProgressTitle => isTamil ? 'ஆவணத் தயார் நிலை' : 'Document Readiness';
  String docsProgressCount(int done, int total) => isTamil
      ? '$total ஆவணங்களில் $done தயார்'
      : '$done of $total documents ready';
  String get docsReadyBadge => isTamil ? 'தயார்' : 'Ready';
  String get docsPendingBadge => isTamil ? 'மீதமுள்ளது' : 'Pending';
  String get docsAllReadyBadge => isTamil ? 'அனைத்தும் தயார்' : 'All Ready';
  String docsUsedInSchemes(int count) => isTamil
      ? '$count திட்டங்களுக்குத் தேவை'
      : 'Needed for $count ${count == 1 ? 'scheme' : 'schemes'}';
  String docsSchemeProgress(int done, int total) =>
      isTamil ? '$done / $total தயார்' : '$done / $total ready';
  String get resetChecklistButton => isTamil ? 'பட்டியலை மீட்டமை' : 'Reset Checklist';
  String get resetChecklistTitle => isTamil ? 'ஆவணப் பட்டியலை மீட்டமைக்கவா?' : 'Reset document checklist?';
  String get resetChecklistMessage => isTamil
      ? 'அனைத்து தயார் என்று குறிக்கப்பட்ட ஆவணங்களும் அழிக்கப்படும்.'
      : 'This will uncheck all documents currently marked as completed.';
  String get docsTip => isTamil
      ? 'குறிப்பு: ஒரு ஆவணத்தைத் தயார் எனக் குறித்தால், அது தேவைப்படும் அனைத்து திட்டங்களிலும் புதுப்பிக்கப்படும்.'
      : 'Tip: Marking a document complete updates progress across every scheme that requires it.';

  (String title, String description) documentInfo(String canonicalKey) {
    if (isTamil) {
      return switch (canonicalKey) {
        'Identity Proof' => ('அடையாளச் சான்று', 'மூத்த குடிமக்கள் அட்டை, பாஸ்போர்ட் அல்லது தேசிய அடையாள அட்டை'),
        'Age Proof' => ('வயதுச் சான்று', 'பிறப்புச் சான்றிதழ் அல்லது பிறந்த தேதி கொண்ட அரசு அடையாள அட்டை'),
        'Address Proof' => ('முகவரிச் சான்று', 'சமீபத்திய மின்சார/நீர் கட்டண ரசீது, வாடகை ஒப்பந்தம் அல்லது வங்கி அறிக்கை'),
        'Bank Details' => ('வங்கி விவரங்கள்', 'நேரடி பணப் பரிமாற்றத்திற்கான வங்கி கணக்கு பாஸ்புக் நகல்'),
        _ => (canonicalKey, 'திட்ட விண்ணப்பத்திற்குத் தேவையான சான்று'),
      };
    }
    return switch (canonicalKey) {
      'Identity Proof' => ('Identity Proof', 'Senior citizen ID, passport, or national ID card'),
      'Age Proof' => ('Age Proof', 'Birth certificate or official ID showing date of birth'),
      'Address Proof' => ('Address Proof', 'Recent utility bill, lease, or bank statement'),
      'Bank Details' => ('Bank Details', 'Account passbook copy for direct benefit transfers'),
      _ => (canonicalKey, 'Required proof for scheme applications'),
    };
  }

  List<(String, String)> get documentChecklist => isTamil
      ? const [
          ('அடையாளச் சான்று', 'மூத்த குடிமக்கள் அட்டை, பாஸ்போர்ட் அல்லது தேசிய அடையாள அட்டை'),
          ('வயதுச் சான்று', 'பிறப்புச் சான்றிதழ் அல்லது பிறந்த தேதி கொண்ட அரசு அடையாள அட்டை'),
          ('முகவரிச் சான்று', 'சமீபத்திய மின்சார/நீர் கட்டண ரசீது, வாடகை ஒப்பந்தம் அல்லது வங்கி அறிக்கை'),
          ('வங்கி விவரங்கள்', 'நேரடி பணப் பரிமாற்றத்திற்கான வங்கி கணக்கு பாஸ்புக் நகல்'),
        ]
      : const [
          ('Identity Proof', 'Senior citizen ID, passport, or national ID card'),
          ('Age Proof', 'Birth certificate or official ID showing date of birth'),
          ('Address Proof', 'Recent utility bill, lease, or bank statement'),
          ('Bank Details', 'Account passbook copy for direct benefit transfers'),
        ];

  // Favourites Screen
  String get favouritesTitle => isTamil ? 'பிடித்தவை' : 'Favourites';
  String get noFavouritesTitle => isTamil ? 'பிடித்த திட்டங்கள் இன்னும் இல்லை' : 'No favourite schemes yet';
  String get noFavouritesSubtitle => isTamil
      ? 'விரைவான அணுகலுக்கு எந்தவொரு திட்டத்திலும் இதய ஐகானைத் தட்டிச் சேமிக்கவும்.'
      : 'Tap the heart icon on any scheme to save it here for quick access.';
  String savedSchemesCount(int count) => isTamil
      ? '$count சேமித்த ${count == 1 ? 'திட்டம்' : 'திட்டங்கள்'}'
      : '$count saved ${count == 1 ? 'scheme' : 'schemes'}';
  String get removeLabel => isTamil ? 'நீக்கு' : 'Remove';
  String get undoLabel => isTamil ? 'மீளமை' : 'Undo';
  String get addedToFavouritesMsg =>
      isTamil ? 'பிடித்தவையில் சேமிக்கப்பட்டது.' : 'Saved to Favourites.';
  String get removedFromFavouritesMsg =>
      isTamil ? 'பிடித்தவையிலிருந்து நீக்கப்பட்டது.' : 'Removed from Favourites.';
  String get clearAllLabel => isTamil ? 'அனைத்தையும் நீக்கு' : 'Clear All';
  String get clearFavouritesTitle =>
      isTamil ? 'அனைத்து பிடித்த திட்டங்களையும் நீக்கவா?' : 'Clear all favourites?';
  String get clearFavouritesMessage => isTamil
      ? 'சேமிக்கப்பட்ட அனைத்து திட்டங்களும் பிடித்தவை பட்டியலிலிருந்து நீக்கப்படும்.'
      : 'This removes every saved scheme from your Favourites list.';

  // Settings Screen
  String get settingsTitle => isTamil ? 'அமைப்புகள் & அணுகல்' : 'Settings & Accessibility';
  String get languageSection => isTamil ? 'மொழி / Language' : 'Language';
  String get languageDescription => isTamil
      ? 'உங்கள் விருப்பமான மொழியைத் தேர்ந்தெடுக்கவும்.'
      : 'Choose your preferred language for the app.';
  String get displaySection => isTamil ? 'திரை & எழுத்து அளவு' : 'Display & Text Size';
  String get appearanceLabel => isTamil ? 'தோற்றம்' : 'Appearance';
  String get themeSystem => isTamil ? 'கணினி' : 'System';
  String get themeLight => isTamil ? 'வெளிச்சம்' : 'Light';
  String get themeDark => isTamil ? 'இருள்' : 'Dark';
  String get textSizeLabel => isTamil ? 'எழுத்து அளவு' : 'Text Size';
  String get decreaseTextSize => isTamil ? 'எழுத்து அளவைக் குறை' : 'Decrease text size';
  String get increaseTextSize => isTamil ? 'எழுத்து அளவை அதிகரி' : 'Increase text size';
  String get textPreviewLabel => isTamil ? 'மாதிரி உரை' : 'Live Preview';
  String get textPreviewSample => isTamil
      ? 'SeniorHub மூலம் உங்கள் நலத் திட்டங்களை எளிதாகப் படிக்கவும்.'
      : 'Easy-to-read text helps you browse senior benefits comfortably.';
  String get highContrastTitle => isTamil ? 'உயர் மாறுபாடு (High Contrast)' : 'High Contrast Mode';
  String get highContrastSubtitle => isTamil
      ? 'எளிதாகப் படிக்க அடர் எழுத்துகளும் தடிமனான எல்லைகளும்.'
      : 'Stronger borders and sharper colors for easier reading.';
  String textScaleName(double scale) {
    final pct = (scale * 100).round();
    if (isTamil) {
      if (scale <= 1.02) return 'சாதாரணம் ($pct%)';
      if (scale <= 1.2) return 'பெரியது ($pct%)';
      if (scale <= 1.38) return 'மிகப் பெரியது ($pct%)';
      return 'அதிகபட்சம் ($pct%)';
    }
    if (scale <= 1.02) return 'Standard ($pct%)';
    if (scale <= 1.2) return 'Large ($pct%)';
    if (scale <= 1.38) return 'Extra Large ($pct%)';
    return 'Maximum ($pct%)';
  }

  String get profileSection => isTamil ? 'சுயவிவரம் & மருத்துவ அடையாளம்' : 'Profile & Medical ID';
  String get preferredNameLabel => isTamil ? 'அழைப்புப் பெயர்' : 'Preferred greeting name';
  String get saveProfileButton => isTamil ? 'சுயவிவரம் & மருத்துவ அடையாளத்தைச் சேமி' : 'Save Profile & Medical ID';
  String get profileSavedMsg => isTamil ? 'சுயவிவரம் மற்றும் மருத்துவ அடையாளம் சேமிக்கப்பட்டது.' : 'Profile & Medical ID saved.';
  String get caregiverPinSection => isTamil ? 'பராமரிப்பாளர் பின் (PIN)' : 'Caregiver Mode PIN';
  String get caregiverPinHint => isTamil
      ? 'மருந்து, சந்திப்பு மற்றும் தொடர்பு மாற்றங்களைப் பாதுகாக்க விருப்ப 4 இலக்க PIN.'
      : 'Optional 4-digit PIN to guard medication, appointment, and contact edits.';
  String get caregiverPinUnlocked => isTamil
      ? 'PIN அமைக்கப்பட்டுள்ளது (தற்போது திறக்கப்பட்டுள்ளது).'
      : 'PIN is set (currently unlocked for edits).';
  String get caregiverPinLocked => isTamil
      ? 'தற்செயலான மாற்றங்களைத் தடுக்க PIN பூட்டப்பட்டுள்ளது.'
      : 'PIN is set and locked to prevent accidental edits.';
  String get setPin => isTamil ? 'PIN அமை' : 'Set PIN';
  String get changePin => isTamil ? 'PIN மாற்று' : 'Change PIN';
  String get lockNow => isTamil ? 'இப்போது பூட்டு' : 'Lock Now';
  String get removePin => isTamil ? 'PIN நீக்கு' : 'Remove PIN';
  String get dataSection => isTamil ? 'தரவு' : 'Data';
  String get restoreDemoData => isTamil ? 'மாதிரித் தரவை மீட்டமை' : 'Restore Sample Demo Data';
  String get resetDemoTitle => isTamil ? 'மாதிரித் தரவை மீட்டமைக்கவா?' : 'Reset demo data?';
  String get resetDemoMessage => isTamil
      ? 'இது அசல் மாதிரி மருந்துகள், சந்திப்புகள், தொடர்புகள் மற்றும் பதிவுகளை மீட்டமைக்கும்.'
      : 'This restores the original sample medications, appointments, contacts, and check-ins.';
  String get resetConfirm => isTamil ? 'மீட்டமை' : 'Reset Data';
  String get sampleRestoredMsg => isTamil ? 'மாதிரித் தரவு மீட்டமைக்கப்பட்டது.' : 'Sample data restored.';

  // Localized scheme content
  LocalizedSchemeContent schemeContent(GovernmentScheme scheme) {
    if (!isTamil) {
      return LocalizedSchemeContent(
        title: scheme.title,
        provider: scheme.provider,
        summary: scheme.summary,
        benefits: scheme.benefits,
        eligibilitySummary: scheme.eligibilitySummary,
        conditions: scheme.conditions,
        requiredDocuments: scheme.requiredDocuments,
        linkLabels: scheme.applicationLinks.map((l) => l.label).toList(),
      );
    }

    return _tamilSchemes[scheme.id] ??
        LocalizedSchemeContent(
          title: scheme.title,
          provider: scheme.provider,
          summary: scheme.summary,
          benefits: scheme.benefits,
          eligibilitySummary: scheme.eligibilitySummary,
          conditions: scheme.conditions,
          requiredDocuments: scheme.requiredDocuments,
          linkLabels: scheme.applicationLinks.map((l) => l.label).toList(),
        );
  }

  static const Map<String, LocalizedSchemeContent> _tamilSchemes = {
    'scheme_pension_1': LocalizedSchemeContent(
      title: 'முதியோர் மாதாந்திர ஓய்வூதியத் திட்டம்',
      provider: 'சமூக நலத் துறை (மாதிரி)',
      summary: '60 வயது மற்றும் அதற்கு மேற்பட்ட தகுதியான மூத்த குடிமக்களுக்கு நேரடி மாதாந்திர வருமான உதவி.',
      benefits: 'இணைக்கப்பட்ட வங்கி கணக்கிற்கு நேரடியாக மாதாந்திர உதவித்தொகை வழங்கப்படும்.',
      eligibilitySummary: '60+ வயது, சரிபார்க்கப்பட்ட குடியிருப்பு மற்றும் திட்ட வருமான வரம்பிற்குள் இருக்க வேண்டும்.',
      conditions: [
        'விண்ணப்பதாரருக்கு செயல்பாட்டில் உள்ள தனி அல்லது கூட்டு வங்கி கணக்கு இருக்க வேண்டும்.',
        'தொடர்ச்சியான உதவித்தொகைக்கு ஆண்டுதோறும் வாழ்வுச் சான்றிதழ் தேவைப்படலாம்.',
        'இதே போன்ற மற்றொரு மாநில முதியோர் ஓய்வூதியத் திட்டத்துடன் இணைத்துப் பெற முடியாது.',
      ],
      requiredDocuments: ['அடையாளச் சான்று', 'வயதுச் சான்று', 'முகவரிச் சான்று', 'வங்கி விவரங்கள்'],
      linkLabels: ['அதிகாரப்பூர்வ ஓய்வூதிய இணையதளம் (மாதிரி)', 'விண்ணப்ப வழிகாட்டி PDF (மாதிரி)'],
    ),
    'scheme_pension_2': LocalizedSchemeContent(
      title: 'மூத்த குடிமக்கள் சேமிப்பு வட்டி உயர்வுத் திட்டம்',
      provider: 'தேசிய கருவூல சேமிப்பு (மாதிரி)',
      summary: 'ஓய்வுக்கால பாதுகாப்பிற்காக அதிக வட்டி விகிதம் வழங்கும் சேமிப்பு வைப்புத் திட்டம்.',
      benefits: 'மூத்த குடிமக்களுக்கான கூடுதல் வட்டி விகிதத்துடன் காலாண்டு வட்டி வழங்கப்படும்.',
      eligibilitySummary: '60+ வயது (அல்லது தகுதியான ஓய்வுபெற்றவர்களுக்கு 55+) வங்கி கணக்கு வைத்திருப்பவர்கள்.',
      conditions: [
        'வைப்பு வரம்பும் பூட்டுக் காலமும் தற்போதைய கருவூல விதிகளுக்கு உட்பட்டவை.',
        'காலாவதியாகும் முன் எடுத்தால் சிறிய வட்டி அபராதம் விதிக்கப்படலாம்.',
      ],
      requiredDocuments: ['அடையாளச் சான்று', 'வயதுச் சான்று', 'வங்கி விவரங்கள்'],
      linkLabels: ['கருவூல சேமிப்பு பதிவு (மாதிரி)'],
    ),
    'scheme_health_1': LocalizedSchemeContent(
      title: 'மூத்த குடிமக்கள் மருத்துவக் காப்பீட்டு அட்டை',
      provider: 'பொது சுகாதாரத் துறை (மாதிரி)',
      summary: 'இணைக்கப்பட்ட மருத்துவமனைகளில் ஆண்டு மருத்துவ சிகிச்சை மற்றும் பரிசோதனை காப்பீடு.',
      benefits: 'பணம் இல்லா உள்நோயாளி சிகிச்சை மற்றும் சலுகை கட்டண வருடாந்திர பரிசோதனைகள்.',
      eligibilitySummary: 'செல்லுபடியாகும் அரசு அடையாள அட்டை மற்றும் குடும்ப விவரங்கள் உள்ள 60+ வயதினர்.',
      conditions: [
        'பணம் இல்லா சிகிச்சை இணைக்கப்பட்ட மருத்துவமனைகளில் மட்டுமே கிடைக்கும்.',
        'முன்பே உள்ள நோய்களுக்கான காப்பீடு காத்திருப்பு விதிகளுக்கு உட்பட்டது.',
      ],
      requiredDocuments: ['அடையாளச் சான்று', 'வயதுச் சான்று', 'முகவரிச் சான்று'],
      linkLabels: ['மருத்துவ அட்டை பதிவு (மாதிரி)', 'இணைக்கப்பட்ட மருத்துவமனைகள் (மாதிரி)'],
    ),
    'scheme_health_2': LocalizedSchemeContent(
      title: 'சலுகை விலை அத்தியாவசிய மருந்துத் திட்டம்',
      provider: 'சமூக மருந்தக வலையமைப்பு (மாதிரி)',
      summary: 'நாள்பட்ட நோய்களுக்கான பொது மருந்துகள் குறைந்த விலையில் வழங்கப்படும்.',
      benefits: 'இரத்த அழுத்தம், சர்க்கரை, இதயம் மற்றும் கண் மருந்துகளில் தள்ளுபடி.',
      eligibilitySummary: 'அங்கீகரிக்கப்பட்ட மருத்துவரின் சீட்டு கொண்ட 60+ வயது மூத்த குடிமக்கள்.',
      conditions: [
        'ஒவ்வொரு முறை மருந்து வாங்கும் போதும் செல்லுபடியாகும் மருத்துவர் சீட்டு அவசியம்.',
        'அங்கீகரிக்கப்பட்ட பொது மருந்துகளுக்கு மட்டுமே தள்ளுபடி பொருந்தும்.',
      ],
      requiredDocuments: ['அடையாளச் சான்று', 'வயதுச் சான்று'],
      linkLabels: ['மருந்தகத் திட்ட இடங்காட்டி (மாதிரி)'],
    ),
    'scheme_travel_1': LocalizedSchemeContent(
      title: 'மூத்த குடிமக்கள் நகரப் போக்குவரத்துச் சலுகை',
      provider: 'மண்டலப் போக்குவரத்து ஆணையம் (மாதிரி)',
      summary: 'உள்ளூர் பேருந்து, மெட்ரோ மற்றும் புறநகர் ரயில் பாஸ்களில் கட்டணச் சலுகை.',
      benefits: 'சலுகை மாதாந்திர பாஸ் மற்றும் பொதுப் போக்குவரத்தில் முன்னுரிமை இருக்கை.',
      eligibilitySummary: 'வயது மற்றும் உள்ளூர் குடியிருப்புச் சான்று உள்ள 60+ வயதினர்.',
      conditions: [
        'பாஸ் மாற்ற முடியாதது; பெயரிடப்பட்டவருக்கு மட்டுமே செல்லுபடியாகும்.',
        'பயணத்தின் போது கேட்டால் அசல் அடையாள அட்டையைக் காட்ட வேண்டும்.',
      ],
      requiredDocuments: ['அடையாளச் சான்று', 'வயதுச் சான்று', 'முகவரிச் சான்று'],
      linkLabels: ['மூத்த குடிமக்கள் பயணப் பாஸ் விண்ணப்பம் (மாதிரி)'],
    ),
    'scheme_travel_2': LocalizedSchemeContent(
      title: 'நீண்ட தூர ரயில் கட்டணச் சலுகை',
      provider: 'தேசிய ரயில் பயணிகள் சேவை (மாதிரி)',
      summary: 'நகரங்களுக்கிடையிலான ரயில் பயணங்களில் கட்டணச் சலுகை மற்றும் கீழ் படுக்கை முன்னுரிமை.',
      benefits: 'தகுதியான கட்டணச் சலுகை மற்றும் முன்பதிவின் போது ஏறுவதற்கான உதவி.',
      eligibilitySummary: 'பயணத்தின் போது வயதுச் சான்று வைத்திருக்கும் 65+ (அல்லது 60+) வயதினர்.',
      conditions: [
        'ரயில் வகுப்பு மற்றும் பருவத்தைப் பொறுத்து சலுகை சதவீதம் மாறுபடும்.',
        'பயணத்தின் போது டிக்கெட்டுடன் வயதுச் சான்றைக் காட்ட வேண்டும்.',
      ],
      requiredDocuments: ['அடையாளச் சான்று', 'வயதுச் சான்று'],
      linkLabels: ['ரயில் மூத்த குடிமக்கள் முன்பதிவு (மாதிரி)'],
    ),
    'scheme_other_1': LocalizedSchemeContent(
      title: 'மின்சாரம் மற்றும் நீர் கட்டணத் தள்ளுபடி',
      provider: 'நகராட்சி சேவைகள் வாரியம் (மாதிரி)',
      summary: 'தகுதியான மூத்த குடிமக்கள் இல்லங்களுக்கு பருவக்கால கட்டணக் கழிவு.',
      benefits: 'தகுதியான கணக்கில் நேரடியாக பில் கழிவு வரவு வைக்கப்படும்.',
      eligibilitySummary: 'பதிவு செய்யப்பட்ட முகவரியில் வசிக்கும் 65+ வயதினர்.',
      conditions: [
        'இணைப்பு விண்ணப்பதாரர் அல்லது வாழ்க்கைத் துணைவரின் பெயரில் இருக்க வேண்டும்.',
        'ஒரு குடும்பத்திற்கு ஒரு முதன்மை வீட்டு முகவரிக்கு மட்டுமே பொருந்தும்.',
      ],
      requiredDocuments: ['அடையாளச் சான்று', 'முகவரிச் சான்று', 'வயதுச் சான்று'],
      linkLabels: ['கட்டணத் தள்ளுபடி விண்ணப்பம் (மாதிரி)'],
    ),
    'scheme_other_2': LocalizedSchemeContent(
      title: 'இலவச சட்ட உதவி & வரி தாக்கல் மையம்',
      provider: 'குடிமை உதவி மையம் (மாதிரி)',
      summary: 'வரி தாக்கல், உயில் மற்றும் நுகர்வோர் உரிமைகளுக்கு தன்னார்வ வழிகாட்டுதல்.',
      benefits: 'கட்டணமின்றி நேரடி அல்லது தொலைபேசி ஆலோசனை அமர்வுகள்.',
      eligibilitySummary: '60 வயது மற்றும் அதற்கு மேற்பட்ட அனைத்து மூத்த குடிமக்களுக்கும் திறந்தது.',
      conditions: [
        'வரி காலங்களில் முன்கூட்டியே நேரம் பதிவு செய்வது பரிந்துரைக்கப்படுகிறது.',
        'முடிந்தவரை நகல்களை மட்டும் கொண்டு வாருங்கள்; அசல் அடையாள அட்டை வைக்கப்படாது.',
      ],
      requiredDocuments: ['அடையாளச் சான்று', 'வயதுச் சான்று'],
      linkLabels: ['சட்ட & வரி மைய நேரம் பதிவு (மாதிரி)'],
    ),
  };
}
