/// Settlement record for an exited mess member (`X`), tracking deposit refund vs dues.
class MemberExitSummary {
  const MemberExitSummary({
    required this.id,
    required this.displayName,
    this.memberCode = 'X',
    this.securityDepositPoisha = 0,
    this.returnableDepositPoisha = 0,
    this.dueAuntBillPoisha = 0,
    this.foodDuePoisha = 0,
    this.othersDuePoisha = 0,
    this.totalDuesPoisha = 0,
    this.paidPoisha = 0,
    this.netDuePoisha = 0,
    this.notes = '',
  });

  factory MemberExitSummary.fromJson(Map<String, dynamic> json) => MemberExitSummary(
        id: (json['id'] as String?) ?? '',
        displayName: (json['displayName'] as String?) ?? '',
        memberCode: (json['memberCode'] as String?) ?? 'X',
        securityDepositPoisha: _asInt(json['securityDepositPoisha']),
        returnableDepositPoisha: _asInt(json['returnableDepositPoisha']),
        dueAuntBillPoisha: _asInt(json['dueAuntBillPoisha']),
        foodDuePoisha: _asInt(json['foodDuePoisha']),
        othersDuePoisha: _asInt(json['othersDuePoisha']),
        totalDuesPoisha: _asInt(json['totalDuesPoisha']),
        paidPoisha: _asInt(json['paidPoisha']),
        netDuePoisha: _asInt(json['netDuePoisha']),
        notes: (json['notes'] as String?) ?? '',
      );

  final String id;
  final String displayName;
  final String memberCode;
  final int securityDepositPoisha;
  final int returnableDepositPoisha;
  final int dueAuntBillPoisha;
  final int foodDuePoisha;
  final int othersDuePoisha;
  final int totalDuesPoisha;
  final int paidPoisha;
  final int netDuePoisha;
  final String notes;
}

class SpecialEventContribution {
  const SpecialEventContribution({required this.memberName, required this.amountPoisha, this.note = ''});

  factory SpecialEventContribution.fromJson(Map<String, dynamic> json) => SpecialEventContribution(
        memberName: (json['memberName'] as String?) ?? '',
        amountPoisha: _asInt(json['amountPoisha']),
        note: (json['note'] as String?) ?? '',
      );

  final String memberName;
  final int amountPoisha;
  final String note;
}

class SpecialEventExpense {
  const SpecialEventExpense({required this.itemName, required this.amountPoisha, this.buyerName = ''});

  factory SpecialEventExpense.fromJson(Map<String, dynamic> json) => SpecialEventExpense(
        itemName: (json['itemName'] as String?) ?? '',
        amountPoisha: _asInt(json['amountPoisha']),
        buyerName: (json['buyerName'] as String?) ?? '',
      );

  final String itemName;
  final int amountPoisha;
  final String buyerName;
}

/// Separate feast / party fund pool (e.g., Duck Party) excluded from daily meal rate.
class SpecialEventSummary {
  const SpecialEventSummary({
    required this.id,
    required this.title,
    this.eventDateIso = '',
    this.notes = '',
    this.contributions = const <SpecialEventContribution>[],
    this.expenses = const <SpecialEventExpense>[],
    this.totalCollectedPoisha = 0,
    this.totalExpensePoisha = 0,
    this.remainingBalancePoisha = 0,
  });

  factory SpecialEventSummary.fromJson(Map<String, dynamic> json) => SpecialEventSummary(
        id: (json['id'] as String?) ?? '',
        title: (json['title'] as String?) ?? '',
        eventDateIso: (json['eventDateIso'] as String?) ?? '',
        notes: (json['notes'] as String?) ?? '',
        contributions: ((json['contributions'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<Map<dynamic, dynamic>>()
            .map((m) => SpecialEventContribution.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
        expenses: ((json['expenses'] as List<dynamic>?) ?? const <dynamic>[])
            .whereType<Map<dynamic, dynamic>>()
            .map((m) => SpecialEventExpense.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
        totalCollectedPoisha: _asInt(json['totalCollectedPoisha']),
        totalExpensePoisha: _asInt(json['totalExpensePoisha']),
        remainingBalancePoisha: _asInt(json['remainingBalancePoisha']),
      );

  final String id;
  final String title;
  final String eventDateIso;
  final String notes;
  final List<SpecialEventContribution> contributions;
  final List<SpecialEventExpense> expenses;
  final int totalCollectedPoisha;
  final int totalExpensePoisha;
  final int remainingBalancePoisha;
}

class HousingMatrixTotals {
  const HousingMatrixTotals({
    this.seatRentPoisha = 0,
    this.gasPoisha = 0,
    this.internetPoisha = 0,
    this.electricityPoisha = 0,
    this.utilityTotalPoisha = 0,
    this.khalaBillPoisha = 0,
    this.housingTotalPoisha = 0,
    this.housingPaidPoisha = 0,
    this.housingDuePoisha = 0,
    this.securityDepositPoisha = 0,
    this.foodMinimumPoisha = 0,
  });

  factory HousingMatrixTotals.fromJson(Map<String, dynamic> json) => HousingMatrixTotals(
        seatRentPoisha: _asInt(json['seatRentPoisha']),
        gasPoisha: _asInt(json['gasPoisha']),
        internetPoisha: _asInt(json['internetPoisha']),
        electricityPoisha: _asInt(json['electricityPoisha']),
        utilityTotalPoisha: _asInt(json['utilityTotalPoisha']),
        khalaBillPoisha: _asInt(json['khalaBillPoisha']),
        housingTotalPoisha: _asInt(json['housingTotalPoisha']),
        housingPaidPoisha: _asInt(json['housingPaidPoisha']),
        housingDuePoisha: _asInt(json['housingDuePoisha']),
        securityDepositPoisha: _asInt(json['securityDepositPoisha']),
        foodMinimumPoisha: _asInt(json['foodMinimumPoisha']),
      );

  final int seatRentPoisha;
  final int gasPoisha;
  final int internetPoisha;
  final int electricityPoisha;
  final int utilityTotalPoisha;
  final int khalaBillPoisha;
  final int housingTotalPoisha;
  final int housingPaidPoisha;
  final int housingDuePoisha;
  final int securityDepositPoisha;
  final int foodMinimumPoisha;
}

int _asInt(Object? val) => val is num ? val.round() : int.tryParse(val?.toString() ?? '') ?? 0;
