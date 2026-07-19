// lib/report/models/vat_report_model.dart
//
// Inalingana na JSON kutoka ReportService::vatReport()
// (agent/assistant/admin variants zote zinarudisha shape ile ile).
//
// {
//   "total_vat": 0,
//   "total_transactions": 0,
//   "report": [
//     { "network": "...", "transactions": 0, "vat": 0 },
//     ...
//   ]
// }

class VatReportModel {
  final double totalVat;
  final int totalTransactions;
  final List<VatNetworkBreakdown> report;

  VatReportModel({
    required this.totalVat,
    required this.totalTransactions,
    required this.report,
  });

  factory VatReportModel.fromJson(Map<String, dynamic> json) {
    return VatReportModel(
      totalVat: _toDouble(json['total_vat']),
      totalTransactions: _toInt(json['total_transactions']),
      report: (json['report'] as List<dynamic>? ?? [])
          .map((e) => VatNetworkBreakdown.fromJson(
                e as Map<String, dynamic>,
              ))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_vat': totalVat,
      'total_transactions': totalTransactions,
      'report': report.map((e) => e.toJson()).toList(),
    };
  }
}

// Kila row ndani ya "report" — mgawanyo wa VAT kwa kila network
class VatNetworkBreakdown {
  final String? network;
  final int transactions;
  final double vat;

  VatNetworkBreakdown({
    this.network,
    required this.transactions,
    required this.vat,
  });

  factory VatNetworkBreakdown.fromJson(Map<String, dynamic> json) {
    return VatNetworkBreakdown(
      network: json['network'] as String?,
      transactions: _toInt(json['transactions']),
      vat: _toDouble(json['vat']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'network': network,
      'transactions': transactions,
      'vat': vat,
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