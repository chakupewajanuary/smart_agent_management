class DailyReconciliationModel {
  final int? id;

  final String openingCashBalance;
  final String openingFloatBalance;

  final String? closingCashBalance;
  final String? closingFloatBalance;

  final String? totalExpenses;
  final String? discrepancy;

  final String? reconciliationStatus;

  DailyReconciliationModel({
    this.id,
    required this.openingCashBalance,
    required this.openingFloatBalance,
    this.closingCashBalance,
    this.closingFloatBalance,
    this.totalExpenses,
    this.discrepancy,
    this.reconciliationStatus,
  });

  factory DailyReconciliationModel.fromJson(
      Map<String, dynamic> json) {
    return DailyReconciliationModel(
      id: json['id'],
      openingCashBalance:
      json['opening_cash_balance'].toString(),

      openingFloatBalance:
      json['opening_float_balance'].toString(),

      closingCashBalance:
      json['closing_cash_balance']?.toString(),

      closingFloatBalance:
      json['closing_float_balance']?.toString(),

      totalExpenses:
      json['total_expenses']?.toString(),

      discrepancy:
      json['discrepancy']?.toString(),

      reconciliationStatus:
      json['reconciliation_status'],
    );
  }
}