// lib/report/pages/report_menu_page.dart
//
// Landing page ya moduli nzima ya Reporting. Inaonyesha menu ya reports
// 6 (Dashboard, Transaction, Commission, VAT, Cash & Float, Expense).
//
// Navigation: Navigator.push + MaterialPageRoute moja kwa moja (sawa na
// mtindo wa AgentDashboard yako), token inapitishwa kama constructor
// parameter kwenda kila page - hakuna named routes.
//
// UAMUZI: reports zote 6 zinaonekana kwa role zote (agent/assistant/
// admin) - ni backend ndiyo inayochuja data ya ndani kulingana na
// role/agent_id (kama ilivyo kwenye Daily Reconciliation).

import 'package:flutter/material.dart';
import '../utils/report_constants.dart';
import '../widgets/report_card.dart';

import 'dashboard_summary_page.dart';
import 'transaction_report_page.dart';
import 'commission_report_page.dart';
import 'vat_report_page.dart';
import 'cash_float_report_page.dart';
import 'expense_report_page.dart';

class _ReportMenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final WidgetBuilder builder;

  const _ReportMenuItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.builder,
  });
}

class ReportMenuPage extends StatelessWidget {
  final String token;

  const ReportMenuPage({super.key, required this.token});

  List<_ReportMenuItem> _menuItems() => [
        _ReportMenuItem(
          title: ReportConstants.dashboardTitle,
          subtitle: 'Muhtasari wa jumla wa biashara yako',
          icon: Icons.dashboard_outlined,
          color: ReportConstants.primary,
          builder: (_) => DashboardSummaryPage(token: token),
        ),
        _ReportMenuItem(
          title: ReportConstants.transactionTitle,
          subtitle: 'Orodha kamili ya miamala yote',
          icon: Icons.receipt_long_outlined,
          color: ReportConstants.success,
          builder: (_) => TransactionReportPage(token: token),
        ),
        _ReportMenuItem(
          title: ReportConstants.commissionTitle,
          subtitle: 'Commission kwa kila network',
          icon: Icons.percent_outlined,
          color: ReportConstants.warning,
          builder: (_) => CommissionReportPage(token: token),
        ),
        _ReportMenuItem(
          title: ReportConstants.vatTitle,
          subtitle: 'VAT iliyokusanywa kwa kila network',
          icon: Icons.request_quote_outlined,
          color: const Color(0xFF1F5FA3),
          builder: (_) => VatReportPage(token: token),
        ),
        _ReportMenuItem(
          title: ReportConstants.cashFloatTitle,
          subtitle: 'Ufunguzi/ufungaji wa siku, cash na float',
          icon: Icons.account_balance_wallet_outlined,
          color: const Color(0xFF0E7C7B),
          builder: (_) => CashFloatReportPage(token: token),
        ),
        _ReportMenuItem(
          title: ReportConstants.expenseTitle,
          subtitle: 'Matumizi yaliyorekodiwa na hali yake',
          icon: Icons.payments_outlined,
          color: ReportConstants.danger,
          builder: (_) => ExpenseReportPage(token: token),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final items = _menuItems();

    return Scaffold(
      backgroundColor: ReportConstants.canvasBackground,
      appBar: AppBar(
        title: const Text('Ripoti'),
        backgroundColor: ReportConstants.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];

          return ReportListCard(
            title: item.title,
            subtitle: item.subtitle,
            leadingIcon: item.icon,
            leadingColor: item.color,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: item.builder),
            ),
          );
        },
      ),
    );
  }
}