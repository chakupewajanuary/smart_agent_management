// lib/report/utils/report_colors.dart
//
// Helper za pamoja za rangi/icons kwa status na network mbalimbali
// zinazotokea kwenye reports. Sasa zinatumia palette rasmi ya brand
// (ReportConstants) badala ya Colors.* za Material generic.

import 'package:flutter/material.dart';
import 'report_constants.dart';

class ReportColors {
  ReportColors._();

  // Status ya jumla: pending / approved / rejected / open / close
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return ReportConstants.success;
      case 'pending':
        return ReportConstants.warning;
      case 'rejected':
        return ReportConstants.danger;
      case 'open':
        return ReportConstants.primary;
      case 'close':
        return ReportConstants.textSecondary;
      default:
        return ReportConstants.textSecondary;
    }
  }

  static IconData statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'pending':
        return Icons.hourglass_top;
      case 'rejected':
        return Icons.cancel;
      case 'open':
        return Icons.lock_open;
      case 'close':
        return Icons.lock;
      default:
        return Icons.info;
    }
  }

  // Rangi ya network - zinabaki tofauti na brand palette kwa makusudi
  // (ni rangi za "identity" za makampuni ya simu, zinasaidia utambuzi
  // wa haraka kwenye chart/badge), lakini zime-tone down kidogo kutoka
  // Material default ili ziendane na uzito wa palette nzima.
  static Color networkColor(String? network) {
    switch (network?.toLowerCase()) {
      case 'vodacom':
        return const Color(0xFFB31F1F); // Vodacom red, toned
      case 'airtel':
        return const Color(0xFFC0392B); // Airtel red, lighter
      case 'yas':
      case 'tigo':
        return const Color(0xFF1F5FA3); // Tigo/Yas blue, toned
      case 'halotel':
        return const Color(0xFF5B3A8E); // Halotel purple, toned
      case 'ttcl':
        return const Color(0xFF0E7C7B); // Ttcl teal, toned
      default:
        return ReportConstants.textSecondary;
    }
  }

  // Rangi chanya/hasi kwa amounts (discrepancy, net movement)
  static Color amountColor(num value) {
    if (value > 0) return ReportConstants.success;
    if (value < 0) return ReportConstants.danger;
    return ReportConstants.textSecondary;
  }
}