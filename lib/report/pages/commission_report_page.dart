// lib/report/pages/commission_report_page.dart

import 'package:flutter/material.dart';

import '../services/report_service.dart';
import '../models/report_filter_model.dart';
import '../models/commission_report_model.dart';
import '../utils/report_constants.dart';
import '../utils/report_colors.dart';
import '../utils/report_formatter.dart';
import '../widgets/report_header.dart';
import '../widgets/report_stat_card.dart';
import '../widgets/report_card.dart';
import '../widgets/loading_report.dart';
import '../widgets/empty_report.dart';
import '../widgets/filter_dialog.dart';

class CommissionReportPage extends StatefulWidget {
  final String token;

  const CommissionReportPage({super.key, required this.token});

  @override
  State<CommissionReportPage> createState() => _CommissionReportPageState();
}

class _CommissionReportPageState extends State<CommissionReportPage> {
  final _service = ReportService();

  CommissionReportModel? _data;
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
      final data = await _service.commissionReport(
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
              title: ReportConstants.commissionTitle,
              subtitle: _data != null
                  ? '${_data!.totalTransactions} miamala'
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
      return const LoadingReport(message: 'Inapakia commission...');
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
          EmptyReport(message: 'Hakuna commission kwa kipindi hiki'),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ReportStatGrid(
          cards: [
            ReportStatCard(
              label: 'Jumla Commission',
              value: ReportFormatter.formatCurrency(data.totalCommission),
              icon: Icons.percent_outlined,
              color: ReportConstants.warning,
            ),
            ReportStatCard(
              label: 'Jumla VAT',
              value: ReportFormatter.formatCurrency(data.totalVat),
              icon: Icons.request_quote_outlined,
              color: const Color(0xFF1F5FA3),
            ),
            ReportStatCard(
              label: 'Net Commission',
              value: ReportFormatter.formatCurrency(data.netCommission),
              icon: Icons.account_balance_wallet_outlined,
              color: ReportConstants.success,
            ),
            ReportStatCard(
              label: 'Jumla Miamala',
              value: '${data.totalTransactions}',
              icon: Icons.receipt_long_outlined,
              color: ReportConstants.primary,
            ),
          ],
        ),

        const SizedBox(height: 12),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'Mgawanyo kwa Network',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: ReportConstants.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 8),

        ...data.report.map(
          (n) => ReportListCard(
            title: n.network ?? 'Haijulikani',
            subtitle: '${n.transactions} miamala',
            trailingValue: ReportFormatter.formatCurrency(n.commission),
            badgeText:
                'Net: ${ReportFormatter.formatCurrency(n.netCommission)}',
            badgeColor: ReportConstants.success,
            leadingIcon: Icons.percent,
            leadingColor: ReportColors.networkColor(n.network),
            footerLeftIcon: Icons.request_quote_outlined,
            footerLeftText: 'VAT: ${ReportFormatter.formatCurrency(n.vat)}',
          ),
        ),
      ],
    );
  }
}