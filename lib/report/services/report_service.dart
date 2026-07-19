// lib/report/services/report_service.dart
//
// Inafuata pattern ile ile ya TransactionService: http package, token
// kama parameter (si global interceptor), Accept + Authorization headers,
// error handling kwa kuchukua data["message"] kutoka response ya Laravel.
//
// Endpoints (kama ulivyothibitisha kwenye route:list):
//   GET /reports/dashboard-summary
//   GET /reports/transactions
//   GET /reports/commissions
//   GET /reports/vat
//   GET /reports/cash-float
//   GET /reports/expenses
//
// NOTE: nimetumia ApiConfig.amsApi kama base (sawa na TransactionService
// kwa endpoints za ndani/local AMS) — niambie kama reports zinatumia base
// tofauti.
//
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../API/config/api_config.dart';

import '../models/report_filter_model.dart';
import '../models/dashboard_summary_model.dart';
import '../models/transaction_report_model.dart';
import '../models/commission_report_model.dart';
import '../models/vat_report_model.dart';
import '../models/cash_float_report_model.dart';
import '../models/expense_report_model.dart';
import '../models/business_summary_report_model.dart';

class ReportService {
  // Sehemu ya pamoja: inajenga Uri yenye query params kutoka filter
  Uri _buildUri(String path, ReportFilterModel? filter) {
    final base = Uri.parse('${ApiConfig.amsApi}$path');

    if (filter == null) return base;

    final params = filter.toQueryParams();
    if (params.isEmpty) return base;

    return base.replace(queryParameters: params);
  }

  // Sehemu ya pamoja: GET request + error handling ya kawaida
  Future<dynamic> _getReport(
    String path,
    String token,
    ReportFilterModel? filter,
  ) async {
    final uri = _buildUri(path, filter);

    final response = await http.get(
      uri,
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data["message"] ?? "Imeshindwa kupata report");
    }

    return data;
  }

  // Dashboard summary
  Future<DashboardSummaryModel> dashboardSummary({
    required String token,
  }) async {
    final data = await _getReport(
      '/reports/dashboard-summary',
      token,
      null, // haina filters
    );

    return DashboardSummaryModel.fromJson(data as Map<String, dynamic>);
  }

  // Transaction report
  Future<TransactionReportModel> transactionReport({
    required String token,
    ReportFilterModel? filter,
  }) async {
    final data = await _getReport('/reports/transactions', token, filter);

    // Backend inarudisha List moja kwa moja (si wrapped kwenye "data")
    return TransactionReportModel.fromJson(data as List<dynamic>);
  }

  // Commission report
  Future<CommissionReportModel> commissionReport({
    required String token,
    ReportFilterModel? filter,
  }) async {
    final data = await _getReport('/reports/commissions', token, filter);

    return CommissionReportModel.fromJson(data as Map<String, dynamic>);
  }

  // VAT report
  Future<VatReportModel> vatReport({
    required String token,
    ReportFilterModel? filter,
  }) async {
    final data = await _getReport('/reports/vat', token, filter);

    return VatReportModel.fromJson(data as Map<String, dynamic>);
  }

  // Cash & Float report
  Future<CashFloatReportModel> cashFloatReport({
    required String token,
    ReportFilterModel? filter,
  }) async {
    final data = await _getReport('/reports/cash-float', token, filter);

    return CashFloatReportModel.fromJson(data as Map<String, dynamic>);
  }

  // Expense report
  //
  // MUHIMU: hii inatumia 'expense_date' kwa date filter (si
  // 'transaction_time'). Hakikisha umefanya fix ya
  // applyDateFilter($query, $request, string $column = 'transaction_time')
  // upande wa Laravel kama nilivyoeleza awali, vinginevyo kutuma
  // start_date/end_date hapa kutarudisha 500 error.
  Future<ExpenseReportModel> expenseReport({
    required String token,
    ReportFilterModel? filter,
  }) async {
    final data = await _getReport('/reports/expenses', token, filter);

    return ExpenseReportModel.fromJson(data as Map<String, dynamic>);
  }

  // Business Summary Report (daily/weekly/monthly) - ina cash, float,
  // capital pamoja na transactions/commission/vat/expenses/profit za
  // kipindi kilichochaguliwa.
  Future<BusinessSummaryReportModel> businessSummaryReport({
    required String token,
    ReportPeriod period = ReportPeriod.daily,
    DateTime? date,
  }) async {
    final params = <String, String>{'period': reportPeriodToString(period)};

    if (date != null) {
      final y = date.year.toString().padLeft(4, '0');
      final m = date.month.toString().padLeft(2, '0');
      final d = date.day.toString().padLeft(2, '0');
      params['date'] = '$y-$m-$d';
    }

    final uri = Uri.parse(
      '${ApiConfig.amsApi}/reports/business-summary',
    ).replace(queryParameters: params);

    final response = await http.get(
      uri,
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data["message"] ?? "Imeshindwa kupata business summary");
    }

    return BusinessSummaryReportModel.fromJson(data as Map<String, dynamic>);
  }
}
