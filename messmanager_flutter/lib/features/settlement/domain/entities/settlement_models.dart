import 'settlement_extra_models.dart';
export 'settlement_extra_models.dart';

class FoodMatrixRow {
  const FoodMatrixRow({
    required this.uid,
    required this.memberCode,
    required this.displayName,
    this.totalPayPoisha = 0,
    this.totalMeals = 0,
    this.totalCostPoisha = 0,
    this.owedOrDuePoisha = 0,
    this.foodMinimumPoisha = 0,
    this.mealAdvancePoisha = 0,
    this.securityDepositPoisha = 0,
  });

  factory FoodMatrixRow.fromJson(Map<String, dynamic> json) => FoodMatrixRow(
        uid: (json['uid'] as String?) ?? '',
        memberCode: (json['memberCode'] as String?) ?? '',
        displayName: (json['displayName'] as String?) ?? '',
        totalPayPoisha: _toInt(json['totalPayPoisha']),
        totalMeals: (json['totalMeals'] as num?)?.toDouble() ?? 0,
        totalCostPoisha: _toInt(json['totalCostPoisha']),
        owedOrDuePoisha: _toInt(json['owedOrDuePoisha']),
        foodMinimumPoisha: _toInt(json['foodMinimumPoisha']),
        mealAdvancePoisha: _toInt(json['mealAdvancePoisha']),
        securityDepositPoisha: _toInt(json['securityDepositPoisha']),
      );

  final String uid;
  final String memberCode;
  final String displayName;
  final int totalPayPoisha;
  final double totalMeals;
  final int totalCostPoisha;
  final int owedOrDuePoisha;
  final int foodMinimumPoisha;
  final int mealAdvancePoisha;
  final int securityDepositPoisha;
}

class HousingMatrixRow {
  const HousingMatrixRow({
    required this.uid,
    required this.memberCode,
    required this.displayName,
    this.seatRentPoisha = 0,
    this.gasPoisha = 0,
    this.internetPoisha = 0,
    this.electricityPoisha = 0,
    this.utilityTotalPoisha = 0,
    this.khalaBillPoisha = 0,
    this.previousDuePoisha = 0,
    this.housingTotalPoisha = 0,
    this.housingPaidPoisha = 0,
    this.housingDuePoisha = 0,
  });

  factory HousingMatrixRow.fromJson(Map<String, dynamic> json) => HousingMatrixRow(
        uid: (json['uid'] as String?) ?? '',
        memberCode: (json['memberCode'] as String?) ?? '',
        displayName: (json['displayName'] as String?) ?? '',
        seatRentPoisha: _toInt(json['seatRentPoisha']),
        gasPoisha: _toInt(json['gasPoisha']),
        internetPoisha: _toInt(json['internetPoisha']),
        electricityPoisha: _toInt(json['electricityPoisha']),
        utilityTotalPoisha: _toInt(json['utilityTotalPoisha']),
        khalaBillPoisha: _toInt(json['khalaBillPoisha']),
        previousDuePoisha: _toInt(json['previousDuePoisha']),
        housingTotalPoisha: _toInt(json['housingTotalPoisha']),
        housingPaidPoisha: _toInt(json['housingPaidPoisha']),
        housingDuePoisha: _toInt(json['housingDuePoisha']),
      );

  final String uid;
  final String memberCode;
  final String displayName;
  final int seatRentPoisha;
  final int gasPoisha;
  final int internetPoisha;
  final int electricityPoisha;
  final int utilityTotalPoisha;
  final int khalaBillPoisha;
  final int previousDuePoisha;
  final int housingTotalPoisha;
  final int housingPaidPoisha;
  final int housingDuePoisha;
}

/// Mess-wide monthly settlement sheet mirroring `Foods Calculation` + `All Calculation`.
class CycleSettlementMatrix {
  const CycleSettlementMatrix({
    required this.messId,
    required this.cycleId,
    required this.cycleLabel,
    this.startDateIso = '',
    this.endDateIso = '',
    this.totalTakaPoisha = 0,
    this.totalBazarPoisha = 0,
    this.cashInHandPoisha = 0,
    this.totalMeals = 0,
    this.mealRatePoisha = 0,
    this.foodRows = const <FoodMatrixRow>[],
    this.housingRows = const <HousingMatrixRow>[],
    this.housingTotals = const HousingMatrixTotals(),
    this.memberExits = const <MemberExitSummary>[],
    this.specialEvents = const <SpecialEventSummary>[],
  });

  factory CycleSettlementMatrix.fromJson(Map<String, dynamic> json) => CycleSettlementMatrix(
        messId: (json['messId'] as String?) ?? '',
        cycleId: (json['cycleId'] as String?) ?? '',
        cycleLabel: (json['cycleLabel'] as String?) ?? '',
        startDateIso: (json['startDateIso'] as String?) ?? '',
        endDateIso: (json['endDateIso'] as String?) ?? '',
        totalTakaPoisha: _toInt(json['totalTakaPoisha']),
        totalBazarPoisha: _toInt(json['totalBazarPoisha']),
        cashInHandPoisha: _toInt(json['cashInHandPoisha']),
        totalMeals: (json['totalMeals'] as num?)?.toDouble() ?? 0,
        mealRatePoisha: _toInt(json['mealRatePoisha']),
        foodRows: ((json['foodRows'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<Map<dynamic, dynamic>>()
            .map((m) => FoodMatrixRow.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
        housingRows: ((json['housingRows'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<Map<dynamic, dynamic>>()
            .map((m) => HousingMatrixRow.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
        housingTotals: json['housingTotals'] is Map
            ? HousingMatrixTotals.fromJson(Map<String, dynamic>.from(json['housingTotals'] as Map))
            : const HousingMatrixTotals(),
        memberExits: ((json['memberExits'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<Map<dynamic, dynamic>>()
            .map((m) => MemberExitSummary.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
        specialEvents: ((json['specialEvents'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<Map<dynamic, dynamic>>()
            .map((m) => SpecialEventSummary.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
      );

  final String messId;
  final String cycleId;
  final String cycleLabel;
  final String startDateIso;
  final String endDateIso;
  final int totalTakaPoisha;
  final int totalBazarPoisha;
  final int cashInHandPoisha;
  final double totalMeals;
  final int mealRatePoisha;
  final List<FoodMatrixRow> foodRows;
  final List<HousingMatrixRow> housingRows;
  final HousingMatrixTotals housingTotals;
  final List<MemberExitSummary> memberExits;
  final List<SpecialEventSummary> specialEvents;
}

int _toInt(Object? val) => val is num ? val.round() : int.tryParse(val?.toString() ?? '') ?? 0;
