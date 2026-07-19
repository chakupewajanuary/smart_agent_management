// lib/report/models/dashboard_summary_model.dart
//
// Inalingana na JSON kutoka ReportService::dashboardSummary()
// (agent/assistant/admin variants zote zinarudisha shape ile ile,
// tofauti ni tu data inayo-filter kwa mtumiaji husika).
//
// {
//   "total_transactions": 0,
//   "total_revenue": 0,
//   "total_commission": 0,
//   "total_vat": 0,
//   "total_expenses": 0,
//   "today_transactions": 0
// }

class DashboardSummaryModel {
  final int totalTransactions;
  final double totalRevenue;
  final double totalCommission;
  final double totalVat;
  final double totalExpenses;
  final int todayTransactions;

  DashboardSummaryModel({
    required this.totalTransactions,
    required this.totalRevenue,
    required this.totalCommission,
    required this.totalVat,
    required this.totalExpenses,
    required this.todayTransactions,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      totalTransactions: _toInt(json['total_transactions']),
      totalRevenue: _toDouble(json['total_revenue']),
      totalCommission: _toDouble(json['total_commission']),
      totalVat: _toDouble(json['total_vat']),
      totalExpenses: _toDouble(json['total_expenses']),
      todayTransactions: _toInt(json['today_transactions']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_transactions': totalTransactions,
      'total_revenue': totalRevenue,
      'total_commission': totalCommission,
      'total_vat': totalVat,
      'total_expenses': totalExpenses,
      'today_transactions': todayTransactions,
    };
  }

  // Net revenue baada ya kutoa commission na expenses (kwa ajili ya UI cards)
  double get netRevenue => totalRevenue - totalCommission - totalExpenses;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}