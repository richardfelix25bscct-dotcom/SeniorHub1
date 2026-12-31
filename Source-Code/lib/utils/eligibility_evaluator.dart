import '../models/government_scheme.dart';

enum IncomeBracket {
  belowLimit,
  aboveLimit,
  unsure,
}

enum EligibilityCriterion {
  minAge,
  govId,
  lowIncome,
  bankAccount,
  localResidency,
  prescription,
  utilityHolder,
}

class EligibilityInput {
  const EligibilityInput({
    required this.age,
    this.incomeBracket = IncomeBracket.belowLimit,
    this.hasGovId = true,
    this.hasBankAccount = true,
    this.isLocalResident = true,
    this.hasPrescription = false,
    this.hasUtilityInName = false,
  });

  final int age;
  final IncomeBracket incomeBracket;
  final bool hasGovId;
  final bool hasBankAccount;
  final bool isLocalResident;
  final bool hasPrescription;
  final bool hasUtilityInName;
}

class EligibilityResult {
  const EligibilityResult({
    required this.scheme,
    required this.matched,
    required this.unmet,
  });

  final GovernmentScheme scheme;
  final List<EligibilityCriterion> matched;
  final List<EligibilityCriterion> unmet;

  bool get isPotentiallySuitable => unmet.isEmpty;
}

abstract final class EligibilityEvaluator {
  static List<EligibilityResult> evaluateAll(
    List<GovernmentScheme> schemes,
    EligibilityInput input,
  ) {
    final results = schemes.map((scheme) => evaluate(scheme, input)).toList();
    results.sort((a, b) {
      if (a.isPotentiallySuitable != b.isPotentiallySuitable) {
        return a.isPotentiallySuitable ? -1 : 1;
      }
      return a.unmet.length.compareTo(b.unmet.length);
    });
    return results;
  }

  static EligibilityResult evaluate(GovernmentScheme scheme, EligibilityInput input) {
    final matched = <EligibilityCriterion>[];
    final unmet = <EligibilityCriterion>[];

    void check(bool ok, EligibilityCriterion criterion) {
      if (ok) {
        matched.add(criterion);
      } else {
        unmet.add(criterion);
      }
    }

    check(input.age >= scheme.minAge, EligibilityCriterion.minAge);

    if (scheme.requiresGovId) {
      check(input.hasGovId, EligibilityCriterion.govId);
    }
    if (scheme.requiresLowIncome) {
      // Treat "unsure" as unmet so users see why income verification is needed.
      check(input.incomeBracket == IncomeBracket.belowLimit, EligibilityCriterion.lowIncome);
    }
    if (scheme.requiresBankAccount) {
      check(input.hasBankAccount, EligibilityCriterion.bankAccount);
    }
    if (scheme.requiresLocalResidency) {
      check(input.isLocalResident, EligibilityCriterion.localResidency);
    }
    if (scheme.requiresPrescription) {
      check(input.hasPrescription, EligibilityCriterion.prescription);
    }
    if (scheme.requiresUtilityHolder) {
      check(input.hasUtilityInName, EligibilityCriterion.utilityHolder);
    }

    return EligibilityResult(scheme: scheme, matched: matched, unmet: unmet);
  }
}
