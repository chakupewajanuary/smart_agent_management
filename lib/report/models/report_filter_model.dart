// lib/report/models/report_filter_model.dart
//
// Filter moja inayotumika kwenye reports zote (Transaction, Commission,
// VAT, Cash & Float, Expense). Query params hizi zinalingana na
// ReportService::applyDateFilter() / applyNetworkFilter() / applyUserFilter()
// upande wa Laravel.
//
// NOTE: si kila report inatumia filters zote tatu — mfano Cash & Float
// inatumia tu date filter (applyDateFilter), sio network/user. Ni sawa
// kuiacha networkId/userId null kwa reports ambazo hazizitumii; backend
// itazipuuza kama hazijatumwa.

class ReportFilterModel {
  final DateTime? startDate;
  final DateTime? endDate;
  final int? networkId;
  final int? userId;

  const ReportFilterModel({
    this.startDate,
    this.endDate,
    this.networkId,
    this.userId,
  });

  // Inabadilisha filter kuwa query params (String -> String) tayari
  // kwa http.get Uri.replace(queryParameters: ...)
  Map<String, String> toQueryParams() {
    final params = <String, String>{};

    if (startDate != null) {
      params['start_date'] = _formatDate(startDate!);
    }
    if (endDate != null) {
      params['end_date'] = _formatDate(endDate!);
    }
    if (networkId != null) {
      params['network_id'] = networkId.toString();
    }
    if (userId != null) {
      params['user_id'] = userId.toString();
    }

    return params;
  }

  // Laravel whereDate() inatarajia 'YYYY-MM-DD'
  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  ReportFilterModel copyWith({
    DateTime? startDate,
    DateTime? endDate,
    int? networkId,
    int? userId,
  }) {
    return ReportFilterModel(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      networkId: networkId ?? this.networkId,
      userId: userId ?? this.userId,
    );
  }
}
