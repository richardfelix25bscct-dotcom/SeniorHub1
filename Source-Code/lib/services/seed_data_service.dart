import '../core/app_constants.dart';
import '../models/appointment.dart';
import '../models/care_guide.dart';
import '../models/daily_check_in.dart';
import '../models/dose_log.dart';
import '../models/emergency_contact.dart';
import '../models/government_scheme.dart';
import '../models/medication.dart';
import '../models/senior_profile.dart';
import '../utils/date_formatters.dart';

abstract final class SeedDataService {
  static SeniorProfile profile() => SeniorProfile.initial();

  static List<Medication> medications(DateTime now) => [
        Medication(
          id: 'med_1',
          profileId: AppConstants.defaultProfileId,
          name: 'Lisinopril',
          dosage: '10 mg tablet',
          instructions: 'Take with a full glass of water before breakfast.',
          frequency: 'Daily',
          scheduledTimes: const ['08:00'],
          remainingQuantity: 24,
          isActive: true,
          createdAt: now.subtract(const Duration(days: 30)),
        ),
        Medication(
          id: 'med_2',
          profileId: AppConstants.defaultProfileId,
          name: 'Vitamin D3',
          dosage: '1000 IU softgel',
          instructions: 'Take with lunch for better absorption.',
          frequency: 'Daily',
          scheduledTimes: const ['13:00'],
          remainingQuantity: 6,
          isActive: true,
          createdAt: now.subtract(const Duration(days: 20)),
        ),
        Medication(
          id: 'med_3',
          profileId: AppConstants.defaultProfileId,
          name: 'Amlodipine',
          dosage: '5 mg tablet',
          instructions: 'Take after dinner. Report dizziness to doctor.',
          frequency: 'Daily',
          scheduledTimes: const ['08:00', '20:00'],
          remainingQuantity: 18,
          isActive: true,
          createdAt: now.subtract(const Duration(days: 45)),
        ),
      ];

  static List<DoseLog> doseLogs(DateTime now) {
    final todayKey = DateFormatters.dateKey(now);
    final yesterdayKey = DateFormatters.dateKey(now.subtract(const Duration(days: 1)));
    return [
      DoseLog(
        id: 'log_1',
        medicationId: 'med_1',
        dateKey: yesterdayKey,
        scheduledTime: '08:00',
        status: DoseStatus.taken,
        loggedAt: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      DoseLog(
        id: 'log_2',
        medicationId: 'med_2',
        dateKey: yesterdayKey,
        scheduledTime: '13:00',
        status: DoseStatus.taken,
        loggedAt: now.subtract(const Duration(days: 1)),
      ),
      DoseLog(
        id: 'log_3',
        medicationId: 'med_3',
        dateKey: yesterdayKey,
        scheduledTime: '20:00',
        status: DoseStatus.skipped,
        loggedAt: now.subtract(const Duration(hours: 14)),
        note: 'Went to sleep early',
      ),
      DoseLog(
        id: 'log_4',
        medicationId: 'med_1',
        dateKey: todayKey,
        scheduledTime: '08:00',
        status: DoseStatus.taken,
        loggedAt: DateTime(now.year, now.month, now.day, 8, 12),
      ),
    ];
  }

  static List<Appointment> appointments(DateTime now) => [
        Appointment(
          id: 'appt_1',
          profileId: AppConstants.defaultProfileId,
          title: 'Blood Pressure Check-up',
          providerName: 'Dr. Anita Sharma',
          location: 'Oakwood Family Clinic, Room 204',
          scheduledAt: DateTime(now.year, now.month, now.day + 2, 10, 30),
          notes: 'Bring morning blood pressure log and medication list.',
          status: AppointmentStatus.scheduled,
        ),
        Appointment(
          id: 'appt_2',
          profileId: AppConstants.defaultProfileId,
          title: 'Annual Vision Screening',
          providerName: 'Dr. Daniel Brooks',
          location: 'ClearView Eye Center, Suite 12',
          scheduledAt: DateTime(now.year, now.month, now.day + 6, 14, 0),
          notes: 'Arrange ride home in case eyes are dilated.',
          status: AppointmentStatus.scheduled,
        ),
        Appointment(
          id: 'appt_3',
          profileId: AppConstants.defaultProfileId,
          title: 'Dental Cleaning',
          providerName: 'Riverfront Dental Care',
          location: '88 Maple Avenue',
          scheduledAt: DateTime(now.year, now.month, now.day - 8, 9, 15),
          notes: 'Completed routine cleaning; next visit in 6 months.',
          status: AppointmentStatus.completed,
        ),
      ];

  static List<DailyCheckIn> checkIns(DateTime now) => [
        DailyCheckIn(
          id: 'ci_1',
          profileId: AppConstants.defaultProfileId,
          dateKey: DateFormatters.dateKey(now.subtract(const Duration(days: 3))),
          moodLevel: MoodLevel.okay,
          systolicBp: 126,
          diastolicBp: 80,
          notes: 'Short walk in the garden.',
          createdAt: now.subtract(const Duration(days: 3)),
        ),
        DailyCheckIn(
          id: 'ci_2',
          profileId: AppConstants.defaultProfileId,
          dateKey: DateFormatters.dateKey(now.subtract(const Duration(days: 2))),
          moodLevel: MoodLevel.great,
          systolicBp: 122,
          diastolicBp: 78,
          notes: 'Slept well and drank 6 glasses of water.',
          createdAt: now.subtract(const Duration(days: 2)),
        ),
        DailyCheckIn(
          id: 'ci_3',
          profileId: AppConstants.defaultProfileId,
          dateKey: DateFormatters.dateKey(now.subtract(const Duration(days: 1))),
          moodLevel: MoodLevel.low,
          systolicBp: 130,
          diastolicBp: 82,
          notes: 'Mild knee stiffness in the evening.',
          createdAt: now.subtract(const Duration(days: 1)),
        ),
      ];

  static List<EmergencyContact> contacts() => const [
        EmergencyContact(
          id: 'con_1',
          profileId: AppConstants.defaultProfileId,
          name: 'Priya Patel',
          relationship: 'Daughter (Primary Caregiver)',
          phoneNumber: '(555) 234-8910',
          isPrimary: true,
          sortOrder: 0,
        ),
        EmergencyContact(
          id: 'con_2',
          profileId: AppConstants.defaultProfileId,
          name: 'Dr. Anita Sharma',
          relationship: 'Primary Physician',
          phoneNumber: '(555) 412-3309',
          isPrimary: false,
          sortOrder: 1,
        ),
        EmergencyContact(
          id: 'con_3',
          profileId: AppConstants.defaultProfileId,
          name: 'Greenfield Pharmacy',
          relationship: 'Local Pharmacy',
          phoneNumber: '(555) 608-1122',
          isPrimary: false,
          sortOrder: 2,
        ),
      ];

  static List<CareGuide> guides() => const [
        CareGuide(
          id: 'guide_1',
          category: 'Safety',
          title: 'Simple Steps to Prevent Falls at Home',
          summary: 'Quick room-by-room checks that keep walkways bright and steady.',
          readMinutes: 3,
          iconKey: 'shield',
          body: [
            'Keep hallways, stairs, and the path from bed to bathroom brightly lit—especially at night using plug-in night lights.',
            'Remove loose throw rugs or secure edges firmly with double-sided grip tape, and keep electrical cords tucked away from walking paths.',
            'Wear supportive, non-slip shoes indoors instead of walking in smooth socks.',
            'Pause for a few seconds when standing up from bed or a chair to let blood pressure settle before stepping forward.',
          ],
        ),
        CareGuide(
          id: 'guide_2',
          category: 'Medication',
          title: 'Staying Consistent With Daily Medications',
          summary: 'Practical habits to avoid missed or double doses.',
          readMinutes: 3,
          iconKey: 'medication',
          body: [
            'Pair each medication with an everyday habit, such as morning tea, lunch, or brushing your teeth before bed.',
            'Check your remaining supply once a week and mark refill reminders before you drop below 7 days.',
            'Never double up on a missed dose unless your doctor or pharmacist specifically advises it.',
            'Keep an updated medication list in your wallet or inside SeniorHub Medical ID for every clinic visit.',
          ],
        ),
        CareGuide(
          id: 'guide_3',
          category: 'Wellness',
          title: 'Gentle Hydration Habits for Energy',
          summary: 'Easy ways to drink enough water even when you do not feel thirsty.',
          readMinutes: 2,
          iconKey: 'water',
          body: [
            'Thirst cues become quieter with age. Keep a lightweight water bottle within easy reach beside your favorite chair.',
            'Take a few sips with every medication and at the start of each meal.',
            'Warm herbal tea, clear soup, and water-rich fruits like melon or oranges all count toward daily hydration.',
            'Watch for signs of dehydration such as dry mouth, headache, sudden fatigue, or feeling lightheaded.',
          ],
        ),
        CareGuide(
          id: 'guide_4',
          category: 'Safety',
          title: 'Spotting Phone and Message Scams',
          summary: 'Stay calm and verify unexpected urgent calls or texts.',
          readMinutes: 3,
          iconKey: 'phone',
          body: [
            'Legitimate banks, clinics, and government agencies will never demand gift cards, wire transfers, or one-time passcodes over the phone.',
            'If a caller claims to be a family member in urgent trouble, hang up calmly and call them back using your saved contact number.',
            'Do not tap links in unexpected text messages about parcel fees, account locks, or prizes.',
            'When in doubt, pause and check with a trusted family caregiver before replying or sharing personal details.',
          ],
        ),
      ];

  static List<GovernmentScheme> schemes() => const [
        GovernmentScheme(
          id: 'scheme_pension_1',
          title: 'Old Age Monthly Pension Scheme',
          category: SchemeCategory.pension,
          provider: 'Social Welfare Department (Sample)',
          summary: 'Direct monthly income support for eligible older adults aged 60 and above.',
          benefits: 'Monthly stipend transferred directly to the linked bank account.',
          eligibilitySummary: 'Age 60+ with verified residency and annual income within the program limit.',
          conditions: [
            'Applicant must maintain an active single or joint bank account.',
            'Annual life verification may be required to continue payouts.',
            'Cannot be combined with duplicate state old-age pension schemes.',
          ],
          requiredDocuments: ['Identity Proof', 'Age Proof', 'Address Proof', 'Bank Details'],
          applicationLinks: [
            SchemeApplicationLink(
              label: 'Official Pension Portal (Sample)',
              url: 'https://example.gov/senior-pension-apply',
            ),
            SchemeApplicationLink(
              label: 'Application Guidelines PDF (Sample)',
              url: 'https://example.gov/senior-pension-guide',
            ),
          ],
          minAge: 60,
          requiresLowIncome: true,
          requiresBankAccount: true,
          requiresLocalResidency: true,
        ),
        GovernmentScheme(
          id: 'scheme_pension_2',
          title: 'Senior Savings Interest Boost',
          category: SchemeCategory.pension,
          provider: 'National Treasury Savings (Sample)',
          summary: 'Higher interest rate savings deposit scheme designed for retirement security.',
          benefits: 'Quarterly interest payouts with preferential senior citizen rates.',
          eligibilitySummary: 'Age 60+ (or 55+ for eligible retirees) with a single or joint bank account.',
          conditions: [
            'Deposit limit and lock-in period follow current treasury rules.',
            'Early withdrawal may incur a nominal interest penalty.',
          ],
          requiredDocuments: ['Identity Proof', 'Age Proof', 'Bank Details'],
          applicationLinks: [
            SchemeApplicationLink(
              label: 'Treasury Savings Enrollment (Sample)',
              url: 'https://example.gov/senior-savings-portal',
            ),
          ],
          minAge: 60,
          requiresBankAccount: true,
        ),
        GovernmentScheme(
          id: 'scheme_health_1',
          title: 'Senior Health Coverage Card',
          category: SchemeCategory.healthcare,
          provider: 'Public Health Department (Sample)',
          summary: 'Annual hospitalization and diagnostic coverage at empanelled clinics and hospitals.',
          benefits: 'Cashless inpatient care and subsidized annual preventive check-ups.',
          eligibilitySummary: 'Age 60+ with valid government ID and registered family details.',
          conditions: [
            'Cashless benefits apply only at network/empanelled hospitals.',
            'Pre-existing condition coverage follows scheme waiting-period terms.',
          ],
          requiredDocuments: ['Identity Proof', 'Age Proof', 'Address Proof'],
          applicationLinks: [
            SchemeApplicationLink(
              label: 'Health Card Registration (Sample)',
              url: 'https://example.gov/senior-health-card',
            ),
            SchemeApplicationLink(
              label: 'Find Empanelled Hospitals (Sample)',
              url: 'https://example.gov/senior-health-hospitals',
            ),
          ],
          minAge: 60,
          requiresLocalResidency: true,
        ),
        GovernmentScheme(
          id: 'scheme_health_2',
          title: 'Subsidized Essential Medicines Program',
          category: SchemeCategory.healthcare,
          provider: 'Community Pharmacy Network (Sample)',
          summary: 'Reduced prices on generic prescriptions for chronic conditions.',
          benefits: 'Discounts on blood pressure, diabetes, cardiac, and vision medications.',
          eligibilitySummary: 'Age 60+ holding a valid doctor prescription from a recognized clinic.',
          conditions: [
            'Valid dated prescription is required at each refill.',
            'Discount applies to approved generic medicine formulations.',
          ],
          requiredDocuments: ['Identity Proof', 'Age Proof'],
          applicationLinks: [
            SchemeApplicationLink(
              label: 'Pharmacy Program Locator (Sample)',
              url: 'https://example.gov/essential-medicines',
            ),
          ],
          minAge: 60,
          requiresPrescription: true,
        ),
        GovernmentScheme(
          id: 'scheme_travel_1',
          title: 'Senior Transit Fare Concession',
          category: SchemeCategory.travel,
          provider: 'Regional Transport Authority (Sample)',
          summary: 'Discounted local bus, metro, and commuter rail passes for seniors.',
          benefits: 'Concessional monthly passes and priority seating on public transit.',
          eligibilitySummary: 'Age 60+ with verified age and local residency proof.',
          conditions: [
            'Pass is non-transferable and valid only for the named holder.',
            'Must carry original ID card when requested during inspection.',
          ],
          requiredDocuments: ['Identity Proof', 'Age Proof', 'Address Proof'],
          applicationLinks: [
            SchemeApplicationLink(
              label: 'Apply for Senior Transit Pass (Sample)',
              url: 'https://example.gov/senior-transit-pass',
            ),
          ],
          minAge: 60,
          requiresLocalResidency: true,
        ),
        GovernmentScheme(
          id: 'scheme_travel_2',
          title: 'Long-Distance Rail Discount Pass',
          category: SchemeCategory.travel,
          provider: 'National Rail Passenger Services (Sample)',
          summary: 'Reduced fares and lower-berth preference on intercity train routes.',
          benefits: 'Eligible fare concessions and assisted boarding requests on booking.',
          eligibilitySummary: 'Age 65+ (or 60+ where applicable) carrying age proof while travelling.',
          conditions: [
            'Concession percentage varies by train class and peak season.',
            'Age proof must be presented alongside the ticket during travel.',
          ],
          requiredDocuments: ['Identity Proof', 'Age Proof'],
          applicationLinks: [
            SchemeApplicationLink(
              label: 'Rail Senior Booking Portal (Sample)',
              url: 'https://example.gov/senior-rail-concession',
            ),
          ],
          minAge: 65,
        ),
        GovernmentScheme(
          id: 'scheme_other_1',
          title: 'Utility Bill Relief Rebate',
          category: SchemeCategory.other,
          provider: 'Municipal Services Board (Sample)',
          summary: 'Seasonal electricity and water bill rebate for qualifying senior households.',
          benefits: 'Automatic billing credit applied directly to eligible utility accounts.',
          eligibilitySummary: 'Age 65+ residing at the registered service address.',
          conditions: [
            'Utility connection must be registered under the applicant or spouse name.',
            'Applies to one primary residential address per household.',
          ],
          requiredDocuments: ['Identity Proof', 'Address Proof', 'Age Proof'],
          applicationLinks: [
            SchemeApplicationLink(
              label: 'Utility Rebate Application (Sample)',
              url: 'https://example.gov/utility-relief-apply',
            ),
          ],
          minAge: 65,
          requiresLowIncome: true,
          requiresLocalResidency: true,
          requiresUtilityHolder: true,
        ),
        GovernmentScheme(
          id: 'scheme_other_2',
          title: 'Free Legal Aid & Tax Filing Clinic',
          category: SchemeCategory.other,
          provider: 'Civic Support Center (Sample)',
          summary: 'Volunteer guidance for senior tax returns, wills, and consumer rights.',
          benefits: 'One-on-one in-person or phone sessions at zero cost.',
          eligibilitySummary: 'Open to all senior citizens aged 60 and above.',
          conditions: [
            'Advance appointment booking is recommended during tax season.',
            'Bring copies only when possible; clinics do not retain original IDs.',
          ],
          requiredDocuments: ['Identity Proof', 'Age Proof'],
          applicationLinks: [
            SchemeApplicationLink(
              label: 'Book Legal & Tax Clinic Slot (Sample)',
              url: 'https://example.gov/senior-legal-clinic',
            ),
          ],
          minAge: 60,
        ),
      ];
}
