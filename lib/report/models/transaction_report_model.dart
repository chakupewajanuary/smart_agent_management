// lib/report/models/transaction_report_model.dart
//
// Inalingana na JSON kutoka ReportService::transactionReport()
// (agent/assistant/admin variants zote zinarudisha list ya shape ile ile).
// Hii ni tofauti na TransactionHistoryModel iliyopo tayari kwenye
// lib/.../models/transaction_history_model.dart — hiyo inatumika kwa
// endpoint tofauti (/network-transactions/{id}), fields zake sizijui
// kwa uhakika, kwa hiyo nimetengeneza model mpya maalum kwa report hii
// badala ya kubahatisha kufanana.
//
// Backend inarudisha List moja kwa moja (si wrapped kwenye "data"):
// [
//   {
//     "id": 1,
//     "reference": "...",
//     "customer_name": "...",
//     "customer_phone": "...",
//     "network": "...",
//     "agent_code": "...",
//     "transaction_type": "...",
//     "amount": 0,
//     "commission": 0,
//     "vat": 0,
//     "status": "...",
//     "performed_by": "...",
//     "transaction_time": "..."
//   },
//   ...
// ]

class TransactionReportItemModel {
  final int id;
  final String? reference;
  final String? customerName;
  final String? customerPhone;
  final String? network;
  final String? agentCode;
  final String? transactionType;
  final double amount;
  final double commission;
  final double vat;
  final String? status;
  final String? performedBy;
  final DateTime? transactionTime;

  TransactionReportItemModel({
    required this.id,
    this.reference,
    this.customerName,
    this.customerPhone,
    this.network,
    this.agentCode,
    this.transactionType,
    required this.amount,
    required this.commission,
    required this.vat,
    this.status,
    this.performedBy,
    this.transactionTime,
  });

  factory TransactionReportItemModel.fromJson(Map<String, dynamic> json) {
    return TransactionReportItemModel(
      id: json['id'] as int,
      reference: json['reference'] as String?,
      customerName: json['customer_name'] as String?,
      customerPhone: json['customer_phone'] as String?,
      network: json['network'] as String?,
      agentCode: json['agent_code'] as String?,
      transactionType: json['transaction_type'] as String?,
      amount: _toDouble(json['amount']),
      commission: _toDouble(json['commission']),
      vat: _toDouble(json['vat']),
      status: json['status'] as String?,
      performedBy: json['performed_by'] as String?,
      transactionTime: json['transaction_time'] != null
          ? DateTime.tryParse(json['transaction_time'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reference': reference,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'network': network,
      'agent_code': agentCode,
      'transaction_type': transactionType,
      'amount': amount,
      'commission': commission,
      'vat': vat,
      'status': status,
      'performed_by': performedBy,
      'transaction_time': transactionTime?.toIso8601String(),
    };
  }
}

// Wrapper ndogo yenye derived totals za orodha nzima — inasaidia
// UI kuonyesha jumla bila kuhesabu upya kila mahali (fold/reduce).
class TransactionReportModel {
  final List<TransactionReportItemModel> items;

  TransactionReportModel(this.items);

  factory TransactionReportModel.fromJson(List<dynamic> json) {
    return TransactionReportModel(
      json
          .map((e) => TransactionReportItemModel.fromJson(
                e as Map<String, dynamic>,
              ))
          .toList(),
    );
  }

  double get totalAmount => items.fold(0.0, (sum, t) => sum + t.amount);
  double get totalCommission =>
      items.fold(0.0, (sum, t) => sum + t.commission);
  double get totalVat => items.fold(0.0, (sum, t) => sum + t.vat);
  int get totalCount => items.length;
}

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}