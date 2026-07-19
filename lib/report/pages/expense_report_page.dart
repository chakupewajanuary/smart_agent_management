// lib/report/pages/expense_report_page.dart

import 'package:flutter/material.dart';

import '../services/report_service.dart';
import '../models/report_filter_model.dart';
import '../models/expense_report_model.dart';
import '../utils/report_constants.dart';
import '../utils/report_colors.dart';
import '../utils/report_formatter.dart';
import '../widgets/report_header.dart';
import '../widgets/report_stat_card.dart';
import '../widgets/report_card.dart';
import '../widgets/loading_report.dart';
import '../widgets/empty_report.dart';
import '../widgets/filter_dialog.dart';

class ExpenseReportPage extends StatefulWidget {
  final String token;

  const ExpenseReportPage({super.key, required this.token});

  @override
  State<ExpenseReportPage> createState() => _ExpenseReportPageState();
}

class _ExpenseReportPageState extends State<ExpenseReportPage> {
  final _service = ReportService();

  ExpenseReportModel? _data;
  ReportFilterModel _filter = const ReportFilterModel();
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // NOTE: hii inatumia 'expense_date' kwa date filter - hakikisha
      // umefanya fix ya applyDateFilter(..., string $column =
      // 'transaction_time') upande wa Laravel, vinginevyo hii itarudisha
      // 500 error mtu akitumia date range.
      final data = await _service.expenseReport(
        token: widget.token,
        filter: _filter,
      );

      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _openFilter() async {
    final result = await showReportFilterDialog(
      context: context,
      initialFilter: _filter,
    );

    if (result != null) {
      setState(() => _filter = result);
      _load();
    }
  }

  bool get _isFilterActive =>
      _filter.startDate != null || _filter.endDate != null;

  void _exportReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kupakua PDF/Excel kunakuja hivi karibuni'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ReportConstants.canvasBackground,
      body: SafeArea(
        child: Column(
          children: [
            ReportHeader(
              title: ReportConstants.expenseTitle,
              subtitle:
                  _data != null ? '${_data!.totalRecords} rekodi' : null,
              isFilterActive: _isFilterActive,
              onFilterTap: _openFilter,
              onExportTap: _exportReport,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingReport(message: 'Inapakia matumizi...');
    }

    if (_error != null) {
      return ListView(
        children: [
          const SizedBox(height: 40),
          EmptyReport(message: _error!, icon: Icons.error_outline),
          Center(
            child: TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Jaribu tena'),
            ),
          ),
        ],
      );
    }

    final data = _data;
    if (data == null || data.report.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 40),
          EmptyReport(message: 'Hakuna matumizi kwa kipindi hiki'),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ReportStatGrid(
          cards: [
            ReportStatCard(
              label: 'Jumla Matumizi',
              value: ReportFormatter.formatCurrency(data.totalExpenses),
              icon: Icons.payments_outlined,
              color: ReportConstants.primary,
            ),
            ReportStatCard(
              label: 'Pending',
              value: ReportFormatter.formatCurrency(data.pendingAmount),
              icon: Icons.hourglass_top,
              color: ReportConstants.warning,
            ),
            ReportStatCard(
              label: 'Approved',
              value: ReportFormatter.formatCurrency(data.approvedAmount),
              icon: Icons.check_circle_outline,
              color: ReportConstants.success,
            ),
            ReportStatCard(
              label: 'Rejected',
              value: ReportFormatter.formatCurrency(data.rejectedAmount),
              icon: Icons.cancel_outlined,
              color: ReportConstants.danger,
            ),
          ],
        ),

        const SizedBox(height: 12),

        ...data.report.map(
          (e) => ReportListCard(
            title: e.expenseType,
            subtitle: e.dailyRecord != null
                ? ReportFormatter.formatDate(e.dailyRecord!.reconciliationDate)
                : null,
            description: e.description,
            trailingValue: ReportFormatter.formatCurrency(e.amount),
            badgeText: expenseStatusToString(e.status),
            badgeColor:
                ReportColors.statusColor(expenseStatusToString(e.status)),
            leadingIcon: ReportColors.statusIcon(
              expenseStatusToString(e.status),
            ),
            leadingColor: ReportColors.statusColor(
              expenseStatusToString(e.status),
            ),
            footerLeftIcon: Icons.person_outline,
            footerLeftText: e.recorder?.fullname ??
                'Recorded by #${e.recordedBy}',
            footerRightIcon: Icons.schedule,
            footerRightText: ReportFormatter.formatDate(e.expenseDate),
          ),
        ),
      ],
    );
  }
}