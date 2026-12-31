"""In-memory bilingual (English & Tamil) schemes and required documents catalog."""

from __future__ import annotations

from dataclasses import dataclass

from ..schemas.common import LanguageCode, SchemeCategory
from ..schemas.eligibility import EligibilityCriterion


@dataclass(frozen=True)
class LocalizedText:
    title: str
    provider: str
    summary: str
    benefits: str
    eligibility_summary: str
    conditions: tuple[str, ...]
    link_labels: tuple[str, ...]


@dataclass(frozen=True)
class SchemeRecord:
    id: str
    category: SchemeCategory
    min_age: int
    required_document_keys: tuple[str, ...]
    application_urls: tuple[str, ...]
    en: LocalizedText
    ta: LocalizedText
    requires_gov_id: bool = True
    requires_low_income: bool = False
    requires_bank_account: bool = False
    requires_local_residency: bool = False
    requires_prescription: bool = False
    requires_utility_holder: bool = False


DOCUMENT_CATALOG: dict[str, dict[LanguageCode, tuple[str, str]]] = {
    "Identity Proof": {
        LanguageCode.en: (
            "Identity Proof",
            "Senior citizen ID, passport, or national ID card",
        ),
        LanguageCode.ta: (
            "அடையாளச் சான்று",
            "மூத்த குடிமக்கள் அட்டை, பாஸ்போர்ட் அல்லது தேசிய அடையாள அட்டை",
        ),
    },
    "Age Proof": {
        LanguageCode.en: (
            "Age Proof",
            "Birth certificate or official ID showing date of birth",
        ),
        LanguageCode.ta: (
            "வயதுச் சான்று",
            "பிறப்புச் சான்றிதழ் அல்லது பிறந்த தேதி கொண்ட அரசு அடையாள அட்டை",
        ),
    },
    "Address Proof": {
        LanguageCode.en: (
            "Address Proof",
            "Recent utility bill, lease, or bank statement",
        ),
        LanguageCode.ta: (
            "முகவரிச் சான்று",
            "சமீபத்திய மின்சார/நீர் கட்டண ரசீது, வாடகை ஒப்பந்தம் அல்லது வங்கி அறிக்கை",
        ),
    },
    "Bank Details": {
        LanguageCode.en: (
            "Bank Details",
            "Account passbook copy for direct benefit transfers",
        ),
        LanguageCode.ta: (
            "வங்கி விவரங்கள்",
            "நேரடி பணப் பரிமாற்றத்திற்கான வங்கி கணக்கு பாஸ்புக் நகல்",
        ),
    },
}

CRITERION_LABELS: dict[LanguageCode, dict[EligibilityCriterion, str]] = {
    LanguageCode.en: {
        EligibilityCriterion.min_age: "Age {min_age}+",
        EligibilityCriterion.gov_id: "Valid government ID & age proof",
        EligibilityCriterion.low_income: "Income within scheme limit",
        EligibilityCriterion.bank_account: "Active bank account",
        EligibilityCriterion.local_residency: "Local residency",
        EligibilityCriterion.prescription: "Valid doctor prescription",
        EligibilityCriterion.utility_holder: "Utility bill in applicant/spouse name",
    },
    LanguageCode.ta: {
        EligibilityCriterion.min_age: "வயது {min_age}+",
        EligibilityCriterion.gov_id: "அரசு அடையாள & வயதுச் சான்று",
        EligibilityCriterion.low_income: "குறைந்த வருமான வரம்பு",
        EligibilityCriterion.bank_account: "செயல்பாட்டில் உள்ள வங்கி கணக்கு",
        EligibilityCriterion.local_residency: "உள்ளூர் குடியிருப்புச் சான்று",
        EligibilityCriterion.prescription: "செல்லுபடியாகும் மருத்துவர் சீட்டு",
        EligibilityCriterion.utility_holder: "குடும்பப் பெயரில் உள்ள கட்டண இணைப்பு",
    },
}

DATA_NOTICE: dict[LanguageCode, str] = {
    LanguageCode.en: (
        "Sample dataset served for development/demo. Replace with verified official "
        "department records and URLs before production release."
    ),
    LanguageCode.ta: (
        "மேம்பாடு மற்றும் மாதிரிக்கான மாதிரித் தரவு. வெளியீட்டிற்கு முன் சரிபார்க்கப்பட்ட "
        "அரசுத் துறை விவரங்களைச் சேர்க்கவும்."
    ),
}

ELIGIBILITY_DISCLAIMER: dict[LanguageCode, str] = {
    LanguageCode.en: (
        "Results are guidance only based on sample rules. Verify final eligibility "
        "with the issuing department."
    ),
    LanguageCode.ta: (
        "இவை மாதிரி விதிகளின் அடிப்படையில் வழிகாட்டுதல் முடிவுகள் மட்டுமே. இறுதித் தகுதியை "
        "சம்பந்தப்பட்ட துறையிடம் உறுதிப்படுத்தவும்."
    ),
}

SCHEMES_CATALOG: tuple[SchemeRecord, ...] = (
    SchemeRecord(
        id="scheme_pension_1",
        category=SchemeCategory.pension,
        min_age=60,
        required_document_keys=("Identity Proof", "Age Proof", "Address Proof", "Bank Details"),
        application_urls=(
            "https://example.gov/senior-pension-apply",
            "https://example.gov/senior-pension-guide",
        ),
        requires_low_income=True,
        requires_bank_account=True,
        requires_local_residency=True,
        en=LocalizedText(
            title="Old Age Monthly Pension Scheme",
            provider="Social Welfare Department (Sample)",
            summary="Direct monthly income support for eligible older adults aged 60 and above.",
            benefits="Monthly stipend transferred directly to the linked bank account.",
            eligibility_summary=(
                "Age 60+ with verified residency and annual income within the program limit."
            ),
            conditions=(
                "Applicant must maintain an active single or joint bank account.",
                "Annual life verification may be required to continue payouts.",
                "Cannot be combined with duplicate state old-age pension schemes.",
            ),
            link_labels=(
                "Official Pension Portal (Sample)",
                "Application Guidelines PDF (Sample)",
            ),
        ),
        ta=LocalizedText(
            title="முதியோர் மாதாந்திர ஓய்வூதியத் திட்டம்",
            provider="சமூக நலத் துறை (மாதிரி)",
            summary="60 வயது மற்றும் அதற்கு மேற்பட்ட தகுதியான மூத்த குடிமக்களுக்கு நேரடி மாதாந்திர வருமான உதவி.",
            benefits="இணைக்கப்பட்ட வங்கி கணக்கிற்கு நேரடியாக மாதாந்திர உதவித்தொகை வழங்கப்படும்.",
            eligibility_summary="60+ வயது, சரிபார்க்கப்பட்ட குடியிருப்பு மற்றும் திட்ட வருமான வரம்பிற்குள் இருக்க வேண்டும்.",
            conditions=(
                "விண்ணப்பதாரருக்கு செயல்பாட்டில் உள்ள தனி அல்லது கூட்டு வங்கி கணக்கு இருக்க வேண்டும்.",
                "தொடர்ச்சியான உதவித்தொகைக்கு ஆண்டுதோறும் வாழ்வுச் சான்றிதழ் தேவைப்படலாம்.",
                "இதே போன்ற மற்றொரு மாநில முதியோர் ஓய்வூதியத் திட்டத்துடன் இணைத்துப் பெற முடியாது.",
            ),
            link_labels=(
                "அதிகாரப்பூர்வ ஓய்வூதிய இணையதளம் (மாதிரி)",
                "விண்ணப்ப வழிகாட்டி PDF (மாதிரி)",
            ),
        ),
    ),
    SchemeRecord(
        id="scheme_pension_2",
        category=SchemeCategory.pension,
        min_age=60,
        required_document_keys=("Identity Proof", "Age Proof", "Bank Details"),
        application_urls=("https://example.gov/senior-savings-portal",),
        requires_bank_account=True,
        en=LocalizedText(
            title="Senior Savings Interest Boost",
            provider="National Treasury Savings (Sample)",
            summary="Higher interest rate savings deposit scheme designed for retirement security.",
            benefits="Quarterly interest payouts with preferential senior citizen rates.",
            eligibility_summary=(
                "Age 60+ (or 55+ for eligible retirees) with a single or joint bank account."
            ),
            conditions=(
                "Deposit limit and lock-in period follow current treasury rules.",
                "Early withdrawal may incur a nominal interest penalty.",
            ),
            link_labels=("Treasury Savings Enrollment (Sample)",),
        ),
        ta=LocalizedText(
            title="மூத்த குடிமக்கள் சேமிப்பு வட்டி உயர்வுத் திட்டம்",
            provider="தேசிய கருவூல சேமிப்பு (மாதிரி)",
            summary="ஓய்வுக்கால பாதுகாப்பிற்காக அதிக வட்டி விகிதம் வழங்கும் சேமிப்பு வைப்புத் திட்டம்.",
            benefits="மூத்த குடிமக்களுக்கான கூடுதல் வட்டி விகிதத்துடன் காலாண்டு வட்டி வழங்கப்படும்.",
            eligibility_summary="60+ வயது (அல்லது தகுதியான ஓய்வுபெற்றவர்களுக்கு 55+) வங்கி கணக்கு வைத்திருப்பவர்கள்.",
            conditions=(
                "வைப்பு வரம்பும் பூட்டுக் காலமும் தற்போதைய கருவூல விதிகளுக்கு உட்பட்டவை.",
                "காலாவதியாகும் முன் எடுத்தால் சிறிய வட்டி அபராதம் விதிக்கப்படலாம்.",
            ),
            link_labels=("கருவூல சேமிப்பு பதிவு (மாதிரி)",),
        ),
    ),
    SchemeRecord(
        id="scheme_health_1",
        category=SchemeCategory.healthcare,
        min_age=60,
        required_document_keys=("Identity Proof", "Age Proof", "Address Proof"),
        application_urls=(
            "https://example.gov/senior-health-card",
            "https://example.gov/senior-health-hospitals",
        ),
        requires_local_residency=True,
        en=LocalizedText(
            title="Senior Health Coverage Card",
            provider="Public Health Department (Sample)",
            summary="Annual hospitalization and diagnostic coverage at empanelled clinics and hospitals.",
            benefits="Cashless inpatient care and subsidized annual preventive check-ups.",
            eligibility_summary="Age 60+ with valid government ID and registered family details.",
            conditions=(
                "Cashless benefits apply only at network/empanelled hospitals.",
                "Pre-existing condition coverage follows scheme waiting-period terms.",
            ),
            link_labels=(
                "Health Card Registration (Sample)",
                "Find Empanelled Hospitals (Sample)",
            ),
        ),
        ta=LocalizedText(
            title="மூத்த குடிமக்கள் மருத்துவக் காப்பீட்டு அட்டை",
            provider="பொது சுகாதாரத் துறை (மாதிரி)",
            summary="இணைக்கப்பட்ட மருத்துவமனைகளில் ஆண்டு மருத்துவ சிகிச்சை மற்றும் பரிசோதனை காப்பீடு.",
            benefits="பணம் இல்லா உள்நோயாளி சிகிச்சை மற்றும் சலுகை கட்டண வருடாந்திர பரிசோதனைகள்.",
            eligibility_summary="செல்லுபடியாகும் அரசு அடையாள அட்டை மற்றும் குடும்ப விவரங்கள் உள்ள 60+ வயதினர்.",
            conditions=(
                "பணம் இல்லா சிகிச்சை இணைக்கப்பட்ட மருத்துவமனைகளில் மட்டுமே கிடைக்கும்.",
                "முன்பே உள்ள நோய்களுக்கான காப்பீடு காத்திருப்பு விதிகளுக்கு உட்பட்டது.",
            ),
            link_labels=(
                "மருத்துவ அட்டை பதிவு (மாதிரி)",
                "இணைக்கப்பட்ட மருத்துவமனைகள் (மாதிரி)",
            ),
        ),
    ),
    SchemeRecord(
        id="scheme_health_2",
        category=SchemeCategory.healthcare,
        min_age=60,
        required_document_keys=("Identity Proof", "Age Proof"),
        application_urls=("https://example.gov/essential-medicines",),
        requires_prescription=True,
        en=LocalizedText(
            title="Subsidized Essential Medicines Program",
            provider="Community Pharmacy Network (Sample)",
            summary="Reduced prices on generic prescriptions for chronic conditions.",
            benefits="Discounts on blood pressure, diabetes, cardiac, and vision medications.",
            eligibility_summary="Age 60+ holding a valid doctor prescription from a recognized clinic.",
            conditions=(
                "Valid dated prescription is required at each refill.",
                "Discount applies to approved generic medicine formulations.",
            ),
            link_labels=("Pharmacy Program Locator (Sample)",),
        ),
        ta=LocalizedText(
            title="சலுகை விலை அத்தியாவசிய மருந்துத் திட்டம்",
            provider="சமூக மருந்தக வலையமைப்பு (மாதிரி)",
            summary="நாள்பட்ட நோய்களுக்கான பொது மருந்துகள் குறைந்த விலையில் வழங்கப்படும்.",
            benefits="இரத்த அழுத்தம், சர்க்கரை, இதயம் மற்றும் கண் மருந்துகளில் தள்ளுபடி.",
            eligibility_summary="அங்கீகரிக்கப்பட்ட மருத்துவரின் சீட்டு கொண்ட 60+ வயது மூத்த குடிமக்கள்.",
            conditions=(
                "ஒவ்வொரு முறை மருந்து வாங்கும் போதும் செல்லுபடியாகும் மருத்துவர் சீட்டு அவசியம்.",
                "அங்கீகரிக்கப்பட்ட பொது மருந்துகளுக்கு மட்டுமே தள்ளுபடி பொருந்தும்.",
            ),
            link_labels=("மருந்தகத் திட்ட இடங்காட்டி (மாதிரி)",),
        ),
    ),
    SchemeRecord(
        id="scheme_travel_1",
        category=SchemeCategory.travel,
        min_age=60,
        required_document_keys=("Identity Proof", "Age Proof", "Address Proof"),
        application_urls=("https://example.gov/senior-transit-pass",),
        requires_local_residency=True,
        en=LocalizedText(
            title="Senior Transit Fare Concession",
            provider="Regional Transport Authority (Sample)",
            summary="Discounted local bus, metro, and commuter rail passes for seniors.",
            benefits="Concessional monthly passes and priority seating on public transit.",
            eligibility_summary="Age 60+ with verified age and local residency proof.",
            conditions=(
                "Pass is non-transferable and valid only for the named holder.",
                "Must carry original ID card when requested during inspection.",
            ),
            link_labels=("Apply for Senior Transit Pass (Sample)",),
        ),
        ta=LocalizedText(
            title="மூத்த குடிமக்கள் நகரப் போக்குவரத்துச் சலுகை",
            provider="மண்டலப் போக்குவரத்து ஆணையம் (மாதிரி)",
            summary="உள்ளூர் பேருந்து, மெட்ரோ மற்றும் புறநகர் ரயில் பாஸ்களில் கட்டணச் சலுகை.",
            benefits="சலுகை மாதாந்திர பாஸ் மற்றும் பொதுப் போக்குவரத்தில் முன்னுரிமை இருக்கை.",
            eligibility_summary="வயது மற்றும் உள்ளூர் குடியிருப்புச் சான்று உள்ள 60+ வயதினர்.",
            conditions=(
                "பாஸ் மாற்ற முடியாதது; பெயரிடப்பட்டவருக்கு மட்டுமே செல்லுபடியாகும்.",
                "பயணத்தின் போது கேட்டால் அசல் அடையாள அட்டையைக் காட்ட வேண்டும்.",
            ),
            link_labels=("மூத்த குடிமக்கள் பயணப் பாஸ் விண்ணப்பம் (மாதிரி)",),
        ),
    ),
    SchemeRecord(
        id="scheme_travel_2",
        category=SchemeCategory.travel,
        min_age=65,
        required_document_keys=("Identity Proof", "Age Proof"),
        application_urls=("https://example.gov/senior-rail-concession",),
        en=LocalizedText(
            title="Long-Distance Rail Discount Pass",
            provider="National Rail Passenger Services (Sample)",
            summary="Reduced fares and lower-berth preference on intercity train routes.",
            benefits="Eligible fare concessions and assisted boarding requests on booking.",
            eligibility_summary="Age 65+ (or 60+ where applicable) carrying age proof while travelling.",
            conditions=(
                "Concession percentage varies by train class and peak season.",
                "Age proof must be presented alongside the ticket during travel.",
            ),
            link_labels=("Rail Senior Booking Portal (Sample)",),
        ),
        ta=LocalizedText(
            title="நீண்ட தூர ரயில் கட்டணச் சலுகை",
            provider="தேசிய ரயில் பயணிகள் சேவை (மாதிரி)",
            summary="நகரங்களுக்கிடையிலான ரயில் பயணங்களில் கட்டணச் சலுகை மற்றும் கீழ் படுக்கை முன்னுரிமை.",
            benefits="தகுதியான கட்டணச் சலுகை மற்றும் முன்பதிவின் போது ஏறுவதற்கான உதவி.",
            eligibility_summary="பயணத்தின் போது வயதுச் சான்று வைத்திருக்கும் 65+ (அல்லது 60+) வயதினர்.",
            conditions=(
                "ரயில் வகுப்பு மற்றும் பருவத்தைப் பொறுத்து சலுகை சதவீதம் மாறுபடும்.",
                "பயணத்தின் போது டிக்கெட்டுடன் வயதுச் சான்றைக் காட்ட வேண்டும்.",
            ),
            link_labels=("ரயில் மூத்த குடிமக்கள் முன்பதிவு (மாதிரி)",),
        ),
    ),
    SchemeRecord(
        id="scheme_other_1",
        category=SchemeCategory.other,
        min_age=65,
        required_document_keys=("Identity Proof", "Address Proof", "Age Proof"),
        application_urls=("https://example.gov/utility-relief-apply",),
        requires_low_income=True,
        requires_local_residency=True,
        requires_utility_holder=True,
        en=LocalizedText(
            title="Utility Bill Relief Rebate",
            provider="Municipal Services Board (Sample)",
            summary="Seasonal electricity and water bill rebate for qualifying senior households.",
            benefits="Automatic billing credit applied directly to eligible utility accounts.",
            eligibility_summary="Age 65+ residing at the registered service address.",
            conditions=(
                "Utility connection must be registered under the applicant or spouse name.",
                "Applies to one primary residential address per household.",
            ),
            link_labels=("Utility Rebate Application (Sample)",),
        ),
        ta=LocalizedText(
            title="மின்சாரம் மற்றும் நீர் கட்டணத் தள்ளுபடி",
            provider="நகராட்சி சேவைகள் வாரியம் (மாதிரி)",
            summary="தகுதியான மூத்த குடிமக்கள் இல்லங்களுக்கு பருவக்கால கட்டணக் கழிவு.",
            benefits="தகுதியான கணக்கில் நேரடியாக பில் கழிவு வரவு வைக்கப்படும்.",
            eligibility_summary="பதிவு செய்யப்பட்ட முகவரியில் வசிக்கும் 65+ வயதினர்.",
            conditions=(
                "இணைப்பு விண்ணப்பதாரர் அல்லது வாழ்க்கைத் துணைவரின் பெயரில் இருக்க வேண்டும்.",
                "ஒரு குடும்பத்திற்கு ஒரு முதன்மை வீட்டு முகவரிக்கு மட்டுமே பொருந்தும்.",
            ),
            link_labels=("கட்டணத் தள்ளுபடி விண்ணப்பம் (மாதிரி)",),
        ),
    ),
    SchemeRecord(
        id="scheme_other_2",
        category=SchemeCategory.other,
        min_age=60,
        required_document_keys=("Identity Proof", "Age Proof"),
        application_urls=("https://example.gov/senior-legal-clinic",),
        en=LocalizedText(
            title="Free Legal Aid & Tax Filing Clinic",
            provider="Civic Support Center (Sample)",
            summary="Volunteer guidance for senior tax returns, wills, and consumer rights.",
            benefits="One-on-one in-person or phone sessions at zero cost.",
            eligibility_summary="Open to all senior citizens aged 60 and above.",
            conditions=(
                "Advance appointment booking is recommended during tax season.",
                "Bring copies only when possible; clinics do not retain original IDs.",
            ),
            link_labels=("Book Legal & Tax Clinic Slot (Sample)",),
        ),
        ta=LocalizedText(
            title="இலவச சட்ட உதவி & வரி தாக்கல் மையம்",
            provider="குடிமை உதவி மையம் (மாதிரி)",
            summary="வரி தாக்கல், உயில் மற்றும் நுகர்வோர் உரிமைகளுக்கு தன்னார்வ வழிகாட்டுதல்.",
            benefits="கட்டணமின்றி நேரடி அல்லது தொலைபேசி ஆலோசனை அமர்வுகள்.",
            eligibility_summary="60 வயது மற்றும் அதற்கு மேற்பட்ட அனைத்து மூத்த குடிமக்களுக்கும் திறந்தது.",
            conditions=(
                "வரி காலங்களில் முன்கூட்டியே நேரம் பதிவு செய்வது பரிந்துரைக்கப்படுகிறது.",
                "முடிந்தவரை நகல்களை மட்டும் கொண்டு வாருங்கள்; அசல் அடையாள அட்டை வைக்கப்படாது.",
            ),
            link_labels=("சட்ட & வரி மைய நேரம் பதிவு (மாதிரி)",),
        ),
    ),
)

SCHEMES_BY_ID: dict[str, SchemeRecord] = {scheme.id: scheme for scheme in SCHEMES_CATALOG}
