// lib/report/pages/transaction_report_page.dart

import 'package:flutter/material.dart';

import '../services/report_service.dart';
import '../models/report_filter_model.dart';
import '../models/transaction_report_model.dart';
import '../utils/report_constants.dart';
import '../utils/report_colors.dart';
import '../utils/report_formatter.dart';
import '../widgets/report_header.dart';
import '../widgets/report_stat_card.dart';
import '../widgets/report_card.dart';
import '../widgets/loading_report.dart';
import '../widgets/empty_report.dart';
import '../widgets/filter_dialog.dart';

class TransactionReportPage extends StatefulWidget {
  final String token;

  const TransactionReportPage({super.key, required this.token});

  @override
  State<TransactionReportPage> createState() => _TransactionReportPageState();
}

class _TransactionReportPageState extends State<TransactionReportPage> {
  final _service = ReportService();

  TransactionReportModel? _data;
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
      final data = await _service.transactionReport(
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
      // networks: null - hakuna orodha halisi ya network_id bado
    );

    if (result != null) {
      setState(() => _filter = result);
      _load();
    }
  }

  bool get _isFilterActive =>
      _filter.startDate != null ||
      _filter.endDate != null ||
      _filter.networkId != null ||
      _filter.userId != null;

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
              title: ReportConstants.transactionTitle,
              subtitle: _data != null
                  ? '${_data!.totalCount} miamala'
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
      return const LoadingReport(message: 'Inapakia miamala...');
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
    if (data == null || data.items.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 40),
          EmptyReport(message: 'Hakuna miamala kwa kipindi hiki'),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ReportStatGrid(
          cards: [
            ReportStatCard(
              label: 'Jumla Amount',
              value: ReportFormatter.formatCurrency(data.totalAmount),
              icon: Icons.payments_outlined,
              color: ReportConstants.primary,
            ),
            ReportStatCard(
              label: 'Jumla Commission',
              value: ReportFormatter.formatCurrency(data.totalCommission),
              icon: Icons.percent_outlined,
              color: ReportConstants.success,
            ),
          ],
        ),

        const SizedBox(height: 12),

        ...data.items.map(
          (t) => ReportListCard(
            title: t.customerName?.isNotEmpty == true
                ? t.customerName!
                : (t.customerPhone ?? 'Mteja hajulikani'),
            subtitle: '${t.network ?? '-'} • ${t.transactionType ?? '-'}',
            trailingValue: ReportFormatter.formatCurrency(t.amount),
            badgeText: t.status,
            badgeColor: ReportColors.statusColor(t.status ?? ''),
            leadingIcon: Icons.swap_horiz,
            leadingColor: ReportColors.networkColor(t.network),
            footerLeftIcon: Icons.person_outline,
            footerLeftText: t.performedBy,
            footerRightIcon: Icons.schedule,
            footerRightText: ReportFormatter.formatDateTime(t.transactionTime),
          ),
        ),
      ],
    );
  }
}