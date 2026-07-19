// lib/report/models/expense_report_model.dart
//
// Inalingana na JSON kutoka ReportService::expenseReport()
// (agent/assistant/admin variants zote zinarudisha shape ile ile).
//
// {
//   "total_expenses": 0,
//   "pending_amount": 0,
//   "approved_amount": 0,
//   "rejected_amount": 0,
//   "total_records": 0,
//   "report": [ { ...raw Expense model, na recorder/approver/dailyRecord
//                 relations zime-load... } ]
// }
//
// NOTE MUHIMU: 'report' hapa ni raw Eloquent collection (tofauti na
// transaction/commission/vat ambazo zina mapped array maalum). Kwa hiyo
// kila row ina column zote za jedwali la expenses PLUS nested objects
// za recorder (User), approver (User), dailyRecord (DailyReconciliation).
//
// - dailyRecord: nimetumia tena DailyReconciliationRecord kutoka
//   cash_float_report_model.dart (hakuna haja ya model mpya).
// - recorder/approver: sina migration ya "users" table, kwa hiyo
//   nimesoma tu 'id' na 'fullname' (fullname ilishatumika kwenye
//   service yako ya awali) — ukiwa na fields zaidi za lazima (phone,
//   role, n.k) niambie tuongeze kwenye ExpenseUserRef.

import 'cash_float_report_model.dart' show DailyReconciliationRecord;

enum ExpenseStatus { pending, approved, rejected }

ExpenseStatus _parseExpenseStatus(String? value) {
  switch (value) {
    case 'approved':
      return ExpenseStatus.approved;
    case 'rejected':
      return ExpenseStatus.rejected;
    case 'pending':
    default:
      return ExpenseStatus.pending;
  }
}

String expenseStatusToString(ExpenseStatus status) {
  switch (status) {
    case ExpenseStatus.approved:
      return 'approved';
    case ExpenseStatus.rejected:
      return 'rejected';
    case ExpenseStatus.pending:
      return 'pending';
  }
}

class ExpenseReportModel {
  final double totalExpenses;
  final double pendingAmount;
  final double approvedAmount;
  final double rejectedAmount;
  final int totalRecords;
  final List<ExpenseRecordModel> report;

  ExpenseReportModel({
    required this.totalExpenses,
    required this.pendingAmount,
    required this.approvedAmount,
    required this.rejectedAmount,
    required this.totalRecords,
    required this.report,
  });

  factory ExpenseReportModel.fromJson(Map<String, dynamic> json) {
    return ExpenseReportModel(
      totalExpenses: _toDouble(json['total_expenses']),
      pendingAmount: _toDouble(json['pending_amount']),
      approvedAmount: _toDouble(json['approved_amount']),
      rejectedAmount: _toDouble(json['rejected_amount']),
      totalRecords: _toInt(json['total_records']),
      report: (json['report'] as List<dynamic>? ?? [])
          .map((e) => ExpenseRecordModel.fromJson(
                e as Map<String, dynamic>,
              ))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_expenses': totalExpenses,
      'pending_amount': pendingAmount,
      'approved_amount': approvedAmount,
      'rejected_amount': rejectedAmount,
      'total_records': totalRecords,
      'report': report.map((e) => e.toJson()).toList(),
    };
  }
}

// Kila row ndani ya "report" — inafuata column halisi za jedwali la
// expenses (kutoka migration).
class ExpenseRecordModel {
  final int id;
  final String expenseType;
  final double amount;
  final String? description;

  final int dailyRecordId;
  final int recordedBy;
  final int? approvedBy;

  final ExpenseStatus status;
  final DateTime expenseDate;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Nested relations (zime-load na backend kwenye ->with([...]))
  final ExpenseUserRef? recorder;
  final ExpenseUserRef? approver;
  final DailyReconciliationRecord? dailyRecord;

  ExpenseRecordModel({
    required this.id,
    required this.expenseType,
    required this.amount,
    this.description,
    required this.dailyRecordId,
    required this.recordedBy,
    this.approvedBy,
    required this.status,
    required this.expenseDate,
    this.createdAt,
    this.updatedAt,
    this.recorder,
    this.approver,
    this.dailyRecord,
  });

  factory ExpenseRecordModel.fromJson(Map<String, dynamic> json) {
    return ExpenseRecordModel(
      id: json['id'] as int,
      expenseType: json['expense_type'] as String,
      amount: _toDouble(json['amount']),
      description: json['description'] as String?,
      dailyRecordId: json['daily_record_id'] as int,
      recordedBy: json['recorded_by'] as int,
      approvedBy: json['approved_by'] as int?,
      status: _parseExpenseStatus(json['status'] as String?),
      expenseDate: DateTime.parse(json['expense_date']),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      recorder: json['recorder'] != null
          ? ExpenseUserRef.fromJson(json['recorder'] as Map<String, dynamic>)
          : null,
      approver: json['approver'] != null
          ? ExpenseUserRef.fromJson(json['approver'] as Map<String, dynamic>)
          : null,
      dailyRecord: json['dailyRecord'] != null
          ? DailyReconciliationRecord.fromJson(
              json['dailyRecord'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'expense_type': expenseType,
      'amount': amount,
      'description': description,
      'daily_record_id': dailyRecordId,
      'recorded_by': recordedBy,
      'approved_by': approvedBy,
      'status': expenseStatusToString(status),
      'expense_date': expenseDate.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'recorder': recorder?.toJson(),
      'approver': approver?.toJson(),
      'dailyRecord': dailyRecord?.toJson(),
    };
  }

  bool get isPending => status == ExpenseStatus.pending;
  bool get isApproved => status == ExpenseStatus.approved;
  bool get isRejected => status == ExpenseStatus.rejected;
}

// Reference nyepesi ya User (recorder/approver) — sehemu ndogo tu
// ya users table ninayoihitaji hakika. Ongeza fields zaidi hapa
// ukishanipa migration/model kamili ya users.
class ExpenseUserRef {
  final int id;
  final String? fullname;

  ExpenseUserRef({
    required this.id,
    this.fullname,
  });

  factory ExpenseUserRef.fromJson(Map<String, dynamic> json) {
    return ExpenseUserRef(
      id: json['id'] as int,
      fullname: json['fullname'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullname': fullname,
    };
  }
}

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}