// lib/report/models/commission_report_model.dart
//
// Inalingana na JSON kutoka ReportService::commissionReport()
// (agent/assistant/admin variants zote zinarudisha shape ile ile).
//
// {
//   "total_commission": 0,
//   "total_vat": 0,
//   "net_commission": 0,
//   "total_transactions": 0,
//   "report": [
//     { "network": "...", "transactions": 0, "commission": 0,
//       "vat": 0, "net_commission": 0 },
//     ...
//   ]
// }

class CommissionReportModel {
  final double totalCommission;
  final double totalVat;
  final double netCommission;
  final int totalTransactions;
  final List<CommissionNetworkBreakdown> report;

  CommissionReportModel({
    required this.totalCommission,
    required this.totalVat,
    required this.netCommission,
    required this.totalTransactions,
    required this.report,
  });

  factory CommissionReportModel.fromJson(Map<String, dynamic> json) {
    return CommissionReportModel(
      totalCommission: _toDouble(json['total_commission']),
      totalVat: _toDouble(json['total_vat']),
      netCommission: _toDouble(json['net_commission']),
      totalTransactions: _toInt(json['total_transactions']),
      report: (json['report'] as List<dynamic>? ?? [])
          .map((e) => CommissionNetworkBreakdown.fromJson(
                e as Map<String, dynamic>,
              ))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_commission': totalCommission,
      'total_vat': totalVat,
      'net_commission': netCommission,
      'total_transactions': totalTransactions,
      'report': report.map((e) => e.toJson()).toList(),
    };
  }
}

// Kila row ndani ya "report" — mgawanyo wa commission kwa kila network
// (Vodacom, Airtel, n.k). "network" inaweza kuwa null kama transaction
// haina networkAccount.network (optional() upande wa Laravel).
class CommissionNetworkBreakdown {
  final String? network;
  final int transactions;
  final double commission;
  final double vat;
  final double netCommission;

  CommissionNetworkBreakdown({
    this.network,
    required this.transactions,
    required this.commission,
    required this.vat,
    required this.netCommission,
  });

  factory CommissionNetworkBreakdown.fromJson(Map<String, dynamic> json) {
    return CommissionNetworkBreakdown(
      network: json['network'] as String?,
      transactions: _toInt(json['transactions']),
      commission: _toDouble(json['commission']),
      vat: _toDouble(json['vat']),
      netCommission: _toDouble(json['net_commission']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'network': network,
      'transactions': transactions,
      'commission': commission,
      'vat': vat,
      'net_commission': netCommission,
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