// lib/report/pages/cash_float_report_page.dart

import 'package:flutter/material.dart';

import '../services/report_service.dart';
import '../models/report_filter_model.dart';
import '../models/cash_float_report_model.dart';
import '../utils/report_constants.dart';
import '../utils/report_colors.dart';
import '../utils/report_formatter.dart';
import '../widgets/report_header.dart';
import '../widgets/report_stat_card.dart';
import '../widgets/report_card.dart';
import '../widgets/loading_report.dart';
import '../widgets/empty_report.dart';
import '../widgets/filter_dialog.dart';

class CashFloatReportPage extends StatefulWidget {
  final String token;

  const CashFloatReportPage({super.key, required this.token});

  @override
  State<CashFloatReportPage> createState() => _CashFloatReportPageState();
}

class _CashFloatReportPageState extends State<CashFloatReportPage> {
  final _service = ReportService();

  CashFloatReportModel? _data;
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
      final data = await _service.cashFloatReport(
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
              title: ReportConstants.cashFloatTitle,
              subtitle: _data != null
                  ? '${_data!.records.length} siku'
                  : null,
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
      return const LoadingReport(message: 'Inapakia Cash & Float...');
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
    if (data == null) {
      return const EmptyReport();
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ReportStatGrid(
          cards: [
            ReportStatCard(
              label: 'Opening Cash',
              value: ReportFormatter.formatCurrency(data.openingCash),
              icon: Icons.login,
              color: ReportConstants.primary,
            ),
            ReportStatCard(
              label: 'Closing Cash',
              value: ReportFormatter.formatCurrency(data.closingCash),
              icon: Icons.logout,
              color: ReportConstants.success,
            ),
            ReportStatCard(
              label: 'Opening Float',
              value: ReportFormatter.formatCurrency(data.openingFloat),
              icon: Icons.account_balance_wallet_outlined,
              color: const Color(0xFF0E7C7B),
            ),
            ReportStatCard(
              label: 'Closing Float',
              value: ReportFormatter.formatCurrency(data.closingFloat),
              icon: Icons.account_balance_wallet,
              color: const Color(0xFF0E7C7B),
            ),
            ReportStatCard(
              label: 'Float Linalopatikana',
              value: ReportFormatter.formatCurrency(data.availableFloat),
              icon: Icons.savings_outlined,
              color: ReportConstants.warning,
            ),
            ReportStatCard(
              label: 'Jumla Matumizi',
              value: ReportFormatter.formatCurrency(data.totalExpenses),
              icon: Icons.payments_outlined,
              color: ReportConstants.danger,
            ),
          ],
        ),

        const SizedBox(height: 12),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'Historia ya Siku',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: ReportConstants.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 8),

        if (data.records.isEmpty)
          const EmptyReport(message: 'Hakuna rekodi kwa kipindi hiki')
        else
          ...data.records.map((r) {
            final statusLabel =
                approvalStatusToString(r.reconciliationStatus);

            return ReportListCard(
              title: ReportFormatter.formatDate(r.reconciliationDate),
              subtitle: typeStatusToString(r.typeStatus) == 'open'
                  ? 'Siku imefunguliwa'
                  : 'Siku imefungwa',
              trailingValue: r.closingCashBalance != null
                  ? ReportFormatter.formatCurrency(r.closingCashBalance!)
                  : '-',
              badgeText: statusLabel,
              badgeColor: ReportColors.statusColor(statusLabel),
              leadingIcon: ReportColors.statusIcon(
                typeStatusToString(r.typeStatus),
              ),
              leadingColor: ReportColors.statusColor(
                typeStatusToString(r.typeStatus),
              ),
              description: r.hasDiscrepancy
                  ? 'Discrepancy: ${ReportFormatter.formatSignedCurrency(r.discrepancy ?? 0)}'
                      '${r.discrepancyReason != null ? ' - ${r.discrepancyReason}' : ''}'
                  : null,
              footerLeftIcon: Icons.badge_outlined,
              footerLeftText: 'Recorded by #${r.recordedBy}',
              footerRightIcon: Icons.schedule,
              footerRightText: ReportFormatter.formatDateTime(r.createdAt),
            );
          }),
      ],
    );
  }
}