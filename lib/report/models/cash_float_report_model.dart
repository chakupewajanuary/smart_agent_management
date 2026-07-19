// lib/report/models/cash_float_report_model.dart
//
// Model hii inalingana na JSON inayorudi kutoka
// ReportService::cashFloatReport() (agent/assistant/admin variants),
// na "records" list inafuata column halisi za jedwali la
// daily_reconciliations (kutoka migration uliyonipa).
//
// Muundo wa JSON kutoka backend:
// {
//   "opening_cash": 0,
//   "closing_cash": 0,
//   "opening_float": 0,
//   "closing_float": 0,
//   "available_float": 0,
//   "expenses": 0,
//   "records": [ { ...daily_reconciliations row... } ]
// }

class CashFloatReportModel {
  final double openingCash;
  final double closingCash;
  final double openingFloat;
  final double closingFloat;
  final double availableFloat;
  final double totalExpenses;
  final List<DailyReconciliationRecord> records;

  CashFloatReportModel({
    required this.openingCash,
    required this.closingCash,
    required this.openingFloat,
    required this.closingFloat,
    required this.availableFloat,
    required this.totalExpenses,
    required this.records,
  });

  factory CashFloatReportModel.fromJson(Map<String, dynamic> json) {
    return CashFloatReportModel(
      openingCash: _toDouble(json['opening_cash']),
      closingCash: _toDouble(json['closing_cash']),
      openingFloat: _toDouble(json['opening_float']),
      closingFloat: _toDouble(json['closing_float']),
      availableFloat: _toDouble(json['available_float']),
      totalExpenses: _toDouble(json['expenses']),
      records: (json['records'] as List<dynamic>? ?? [])
          .map((e) => DailyReconciliationRecord.fromJson(
                e as Map<String, dynamic>,
              ))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'opening_cash': openingCash,
      'closing_cash': closingCash,
      'opening_float': openingFloat,
      'closing_float': closingFloat,
      'available_float': availableFloat,
      'expenses': totalExpenses,
      'records': records.map((e) => e.toJson()).toList(),
    };
  }

  // Net movement ya cash siku husika (closing - opening)
  double get netCashMovement => closingCash - openingCash;

  // Net movement ya float
  double get netFloatMovement => closingFloat - openingFloat;
}

// Status ya aina ya record: siku ilifunguliwa au kufungwa
enum ReconciliationTypeStatus { open, close }

// Status ya approval ya reconciliation
enum ReconciliationApprovalStatus { pending, approved, rejected }

ReconciliationTypeStatus _parseTypeStatus(String? value) {
  switch (value) {
    case 'open':
      return ReconciliationTypeStatus.open;
    case 'close':
    default:
      return ReconciliationTypeStatus.close;
  }
}

ReconciliationApprovalStatus _parseApprovalStatus(String? value) {
  switch (value) {
    case 'approved':
      return ReconciliationApprovalStatus.approved;
    case 'rejected':
      return ReconciliationApprovalStatus.rejected;
    case 'pending':
    default:
      return ReconciliationApprovalStatus.pending;
  }
}

String typeStatusToString(ReconciliationTypeStatus status) {
  return status == ReconciliationTypeStatus.open ? 'open' : 'close';
}

String approvalStatusToString(ReconciliationApprovalStatus status) {
  switch (status) {
    case ReconciliationApprovalStatus.approved:
      return 'approved';
    case ReconciliationApprovalStatus.rejected:
      return 'rejected';
    case ReconciliationApprovalStatus.pending:
      return 'pending';
  }
}

// Represents each row ndani ya "records" (jedwali la daily_reconciliations).
// Fields hizi zinafuata migration yako halisi bila makisio.
class DailyReconciliationRecord {
  final int id;
  final int agentId;
  final int recordedBy;
  final int? approvedBy;

  final double? openingCashBalance;
  final double? openingFloatBalance;
  final double? closingCashBalance;
  final double? closingFloatBalance;

  final double? totalOpeningBalance;
  final double totalExpenses;
  final double? totalClosingBalance;

  final double? discrepancy;
  final String? discrepancyReason;

  final ReconciliationTypeStatus typeStatus;
  final ReconciliationApprovalStatus reconciliationStatus;

  final DateTime reconciliationDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DailyReconciliationRecord({
    required this.id,
    required this.agentId,
    required this.recordedBy,
    this.approvedBy,
    this.openingCashBalance,
    this.openingFloatBalance,
    this.closingCashBalance,
    this.closingFloatBalance,
    this.totalOpeningBalance,
    required this.totalExpenses,
    this.totalClosingBalance,
    this.discrepancy,
    this.discrepancyReason,
    required this.typeStatus,
    required this.reconciliationStatus,
    required this.reconciliationDate,
    this.createdAt,
    this.updatedAt,
  });

  factory DailyReconciliationRecord.fromJson(Map<String, dynamic> json) {
    return DailyReconciliationRecord(
      id: json['id'] as int,
      agentId: json['agent_id'] as int,
      recordedBy: json['recorded_by'] as int,
      approvedBy: json['approved_by'] as int?,
      openingCashBalance: _toNullableDouble(json['opening_cash_balance']),
      openingFloatBalance: _toNullableDouble(json['opening_float_balance']),
      closingCashBalance: _toNullableDouble(json['closing_cash_balance']),
      closingFloatBalance: _toNullableDouble(json['closing_float_balance']),
      totalOpeningBalance: _toNullableDouble(json['total_opening_balance']),
      totalExpenses: _toDouble(json['total_expenses']),
      totalClosingBalance: _toNullableDouble(json['total_closing_balance']),
      discrepancy: _toNullableDouble(json['discrepancy']),
      discrepancyReason: json['discrepancy_reason'] as String?,
      typeStatus: _parseTypeStatus(json['type_status'] as String?),
      reconciliationStatus:
          _parseApprovalStatus(json['reconciliation_status'] as String?),
      reconciliationDate: DateTime.parse(json['reconciliation_date']),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'agent_id': agentId,
      'recorded_by': recordedBy,
      'approved_by': approvedBy,
      'opening_cash_balance': openingCashBalance,
      'opening_float_balance': openingFloatBalance,
      'closing_cash_balance': closingCashBalance,
      'closing_float_balance': closingFloatBalance,
      'total_opening_balance': totalOpeningBalance,
      'total_expenses': totalExpenses,
      'total_closing_balance': totalClosingBalance,
      'discrepancy': discrepancy,
      'discrepancy_reason': discrepancyReason,
      'type_status': typeStatusToString(typeStatus),
      'reconciliation_status': approvalStatusToString(reconciliationStatus),
      'reconciliation_date': reconciliationDate.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Kama kuna discrepancy kubwa ya zaidi ya 0 (either upande)
  bool get hasDiscrepancy => (discrepancy ?? 0) != 0;

  bool get isApproved =>
      reconciliationStatus == ReconciliationApprovalStatus.approved;

  bool get isPending =>
      reconciliationStatus == ReconciliationApprovalStatus.pending;

  bool get isRejected =>
      reconciliationStatus == ReconciliationApprovalStatus.rejected;
}

// Helper: inasaidia kubadili int/String/null kuwa double bila kuvunja app
// (Laravel wakati mwingine inarudisha number kama string kutoka DB).
double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

// Kama ile ya juu lakini inaruhusu null (kwa columns zenye ->nullable())
double? _toNullableDouble(dynamic value) {
  if (value == null) return null;
  return _toDouble(value);
}