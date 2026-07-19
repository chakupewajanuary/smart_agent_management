// lib/report/utils/report_constants.dart
//
// Constants za pamoja zinazotumika kwenye moduli nzima ya Reporting.
// Sehemu ya rangi (hex) hapa chini ndiyo msingi wa design system
// tuliyokubaliana - fintech/agent-banking palette, si Material default.

import 'package:flutter/material.dart';

class ReportConstants {
  ReportConstants._();

  // ---------------------------------------------------------------------
  // BRAND PALETTE (design system) - hex values rasmi
  // ---------------------------------------------------------------------

  // Rangi ya uaminifu/usalama - headers, primary buttons, active states
  static const Color primary = Color(0xFF1A2456); // Deep Indigo

  // Fedha zinazoingia / faida - revenue, approved, credit
  static const Color success = Color(0xFF0F7A5C); // Emerald

  // Pending / tahadhari
  static const Color warning = Color(0xFFB8790A); // Aged brass amber

  // Rejected / discrepancy / hasara
  static const Color danger = Color(0xFFA3312A); // Brick

  // Neutral canvas
  static const Color canvasBackground = Color(0xFFF7F8FA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1C1F26);
  static const Color textSecondary = Color(0xFF6B7280);

  // Upana wa left-accent border kwenye report cards (signature element)
  static const double cardAccentWidth = 4.0;

  // ---------------------------------------------------------------------
  // Currency
  // ---------------------------------------------------------------------
  static const String currencySymbol = 'TZS';

  // ---------------------------------------------------------------------
  // Majina ya page/menu titles
  // ---------------------------------------------------------------------
  static const String dashboardTitle = 'Dashboard Summary';
  static const String transactionTitle = 'Transaction Report';
  static const String commissionTitle = 'Commission Report';
  static const String vatTitle = 'VAT Report';
  static const String cashFloatTitle = 'Cash & Float Report';
  static const String expenseTitle = 'Expense Report';

  // ---------------------------------------------------------------------
  // Networks (zinafanana na networkPrefixes ndani ya TransactionService)
  // ---------------------------------------------------------------------
  static const List<String> networkNames = [
    'VodaCom',
    'Airtel',
    'Yas',
    'Halotel',
    'Ttcl',
  ];

  // ---------------------------------------------------------------------
  // Status values (zinalingana na migration enums)
  // ---------------------------------------------------------------------
  static const String statusPending = 'pending';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';

  static const String typeOpen = 'open';
  static const String typeClose = 'close';

  // ---------------------------------------------------------------------
  // Misc
  // ---------------------------------------------------------------------
  static const int defaultPageSize = 20;
  static const String apiDateFormat = 'yyyy-MM-dd';
  static const String displayDateFormat = 'dd/MM/yyyy';
  static const String displayDateTimeFormat = 'dd/MM/yyyy HH:mm';
}
