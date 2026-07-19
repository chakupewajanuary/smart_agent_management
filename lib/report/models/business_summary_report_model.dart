// lib/report/models/business_summary_report_model.dart
//
// Inalingana na JSON kutoka ReportService::businessSummaryReport()
// (endpoint mpya: GET /reports/business-summary?period=daily|weekly|monthly)
//
// {
//   "period": "daily",
//   "start_date": "2026-07-19",
//   "end_date": "2026-07-19",
//   "total_transactions": 0,
//   "total_amount": 0,
//   "total_commission": 0,
//   "total_vat": 0,
//   "total_expenses": 0,
//   "total_profit": 0,
//   "current_cash": 0,
//   "current_float": 0,
//   "total_capital": 0
// }

enum ReportPeriod { daily, weekly, monthly }

String reportPeriodToString(ReportPeriod period) {
  switch (period) {
    case ReportPeriod.daily:
      return 'daily';
    case ReportPeriod.weekly:
      return 'weekly';
    case ReportPeriod.monthly:
      return 'monthly';
  }
}

ReportPeriod parseReportPeriod(String? value) {
  switch (value) {
    case 'weekly':
      return ReportPeriod.weekly;
    case 'monthly':
      return ReportPeriod.monthly;
    case 'daily':
    default:
      return ReportPeriod.daily;
  }
}

class BusinessSummaryReportModel {
  final ReportPeriod period;
  final DateTime startDate;
  final DateTime endDate;

  final int totalTransactions;
  final double totalAmount;
  final double totalCommission;
  final double totalVat;
  final double totalExpenses;
  final double totalProfit;

  final double currentCash;
  final double currentFloat;
  final double totalCapital;

  BusinessSummaryReportModel({
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.totalTransactions,
    required this.totalAmount,
    required this.totalCommission,
    required this.totalVat,
    required this.totalExpenses,
    required this.totalProfit,
    required this.currentCash,
    required this.currentFloat,
    required this.totalCapital,
  });

  factory BusinessSummaryReportModel.fromJson(Map<String, dynamic> json) {
    return BusinessSummaryReportModel(
      period: parseReportPeriod(json['period'] as String?),
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      totalTransactions: _toInt(json['total_transactions']),
      totalAmount: _toDouble(json['total_amount']),
      totalCommission: _toDouble(json['total_commission']),
      totalVat: _toDouble(json['total_vat']),
      totalExpenses: _toDouble(json['total_expenses']),
      totalProfit: _toDouble(json['total_profit']),
      currentCash: _toDouble(json['current_cash']),
      currentFloat: _toDouble(json['current_float']),
      totalCapital: _toDouble(json['total_capital']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'period': reportPeriodToString(period),
      'start_date': startDate.toIso8601String().substring(0, 10),
      'end_date': endDate.toIso8601String().substring(0, 10),
      'total_transactions': totalTransactions,
      'total_amount': totalAmount,
      'total_commission': totalCommission,
      'total_vat': totalVat,
      'total_expenses': totalExpenses,
      'total_profit': totalProfit,
      'current_cash': currentCash,
      'current_float': currentFloat,
      'total_capital': totalCapital,
    };
  }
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
