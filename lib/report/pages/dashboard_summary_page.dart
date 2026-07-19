// lib/report/pages/dashboard_summary_page.dart
//
// Full business summary - Muhtasari wa Kipindi (transactions, amount,
// commission, vat, expenses, profit) + Hali ya Sasa (cash, float,
// capital). Ina period selector (Leo/Wiki/Mwezi).
//
// Muundo wa UI unafuata rhythm ile ile ya AgentDashboard yako halisi:
// sections zenye vichwa + Row za Expanded cards (2 kwa row), si
// GridView ya kawaida ya "web dashboard".

import 'package:flutter/material.dart';

import '../services/report_service.dart';
import '../models/business_summary_report_model.dart';
import '../utils/report_constants.dart';
import '../utils/report_formatter.dart';
import '../widgets/report_stat_card.dart';
import '../widgets/report_card.dart';
import '../widgets/loading_report.dart';
import '../widgets/empty_report.dart';

import 'transaction_report_page.dart';
import 'commission_report_page.dart';
import 'vat_report_page.dart';
import 'cash_float_report_page.dart';
import 'expense_report_page.dart';

class DashboardSummaryPage extends StatefulWidget {
  final String token;

  const DashboardSummaryPage({super.key, required this.token});

  @override
  State<DashboardSummaryPage> createState() => _DashboardSummaryPageState();
}

class _DashboardSummaryPageState extends State<DashboardSummaryPage> {
  final _service = ReportService();

  ReportPeriod _period = ReportPeriod.daily;
  BusinessSummaryReportModel? _data;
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
      final data = await _service.businessSummaryReport(
        token: widget.token,
        period: _period,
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

  void _changePeriod(ReportPeriod period) {
    if (period == _period) return;
    setState(() => _period = period);
    _load();
  }

  void _exportSummary() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kupakua PDF/Excel kunakuja hivi karibuni')),
    );
  }

  void _goTo(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ReportConstants.canvasBackground,
      appBar: AppBar(
        title: const Text(ReportConstants.dashboardTitle),
        backgroundColor: ReportConstants.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _exportSummary,
            icon: const Icon(Icons.ios_share),
            tooltip: 'Pakua Report',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: Column(
          children: [
            _buildPeriodSelector(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    Widget tab(String label, ReportPeriod period) {
      final isSelected = _period == period;
      return Expanded(
        child: GestureDetector(
          onTap: () => _changePeriod(period),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? ReportConstants.primary
                  : ReportConstants.cardBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? ReportConstants.primary
                    : Colors.grey.shade300,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected ? Colors.white : ReportConstants.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      child: Row(
        children: [
          tab('Leo', ReportPeriod.daily),
          tab('Wiki hii', ReportPeriod.weekly),
          tab('Mwezi huu', ReportPeriod.monthly),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 20, 14, 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: ReportConstants.textPrimary,
        ),
      ),
    );
  }

  Widget _row(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingReport(message: 'Inapakia muhtasari...');
    }

    if (_error != null) {
      return ListView(
        children: [
          const SizedBox(height: 60),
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            '${ReportFormatter.formatDate(data.startDate)}'
            '${data.startDate != data.endDate ? ' - ${ReportFormatter.formatDate(data.endDate)}' : ''}',
            style: const TextStyle(
              color: ReportConstants.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        _sectionTitle('Muhtasari wa Kipindi'),

        _row([
          ReportStatCard(
            label: 'Jumla Miamala',
            value: '${data.totalTransactions}',
            icon: Icons.receipt_long_outlined,
            color: ReportConstants.primary,
            onTap: () => _goTo(TransactionReportPage(token: widget.token)),
          ),
          ReportStatCard(
            label: 'Commission',
            value: ReportFormatter.formatCurrency(data.totalCommission),
            icon: Icons.percent_outlined,
            color: ReportConstants.warning,
            onTap: () => _goTo(CommissionReportPage(token: widget.token)),
          ),
        ]),

        const SizedBox(height: 12),

        _row([
          ReportStatCard(
            label: 'VAT',
            value: ReportFormatter.formatCurrency(data.totalVat),
            icon: Icons.request_quote_outlined,
            color: const Color(0xFF1F5FA3),
            onTap: () => _goTo(VatReportPage(token: widget.token)),
          ),
          ReportStatCard(
            label: 'Matumizi',
            value: ReportFormatter.formatCurrency(data.totalExpenses),
            icon: Icons.payments_outlined,
            color: ReportConstants.danger,
            onTap: () => _goTo(ExpenseReportPage(token: widget.token)),
          ),
        ]),

        const SizedBox(height: 12),

        _row([
          ReportStatCard(
            label: 'Faida (Profit)',
            value: ReportFormatter.formatSignedCurrency(data.totalProfit),
            icon: data.totalProfit >= 0
                ? Icons.trending_up
                : Icons.trending_down,
            color: data.totalProfit >= 0
                ? ReportConstants.success
                : ReportConstants.danger,
          ),
          ReportStatCard(
            label: 'Kiasi cha Miamala (Volume)',
            value: ReportFormatter.formatCurrency(data.totalAmount),
            icon: Icons.swap_horiz,
            color: ReportConstants.textSecondary,
            onTap: () => _goTo(TransactionReportPage(token: widget.token)),
          ),
        ]),

        _sectionTitle('Hali ya Sasa'),

        _row([
          ReportStatCard(
            label: 'Cash Iliyopo',
            value: ReportFormatter.formatCurrency(data.currentCash),
            icon: Icons.payments,
            color: ReportConstants.success,
            onTap: () => _goTo(CashFloatReportPage(token: widget.token)),
          ),
          ReportStatCard(
            label: 'Float Iliyopo',
            value: ReportFormatter.formatCurrency(data.currentFloat),
            icon: Icons.account_balance_wallet_outlined,
            color: const Color(0xFF0E7C7B),
            onTap: () => _goTo(CashFloatReportPage(token: widget.token)),
          ),
        ]),

        const SizedBox(height: 16),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  ReportConstants.primary,
                  ReportConstants.primary.withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.savings, color: Colors.white, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jumla ya Capital (Float + Cash + Profit)',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ReportFormatter.formatCurrency(data.totalCapital),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        _sectionTitle('Angalia Ripoti Nyingine'),

        ReportListCard(
          title: ReportConstants.cashFloatTitle,
          subtitle: 'Ufunguzi/ufungaji wa siku, cash na float',
          leadingIcon: Icons.account_balance_wallet_outlined,
          leadingColor: const Color(0xFF0E7C7B),
          onTap: () => _goTo(CashFloatReportPage(token: widget.token)),
        ),
      ],
    );
  }
}
