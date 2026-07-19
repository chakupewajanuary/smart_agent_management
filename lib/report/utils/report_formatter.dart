// lib/report/utils/report_formatter.dart
//
// Formatter za pamoja kwa reports zote (currency, tarehe, percentage).
//
// NOTE: sijatumia package ya `intl` kwa sababu sina uhakika kama
// tayari ipo kwenye pubspec.yaml yako. Formatting hapa chini ni pure
// Dart (manual thousand-separator). Kama project yako tayari ina
// `intl` iliyoongezwa (pubspec.yaml ina intl: ^...), niambie na
// nitaifanya rahisi zaidi kwa kutumia NumberFormat/DateFormat badala
// ya hii manual logic.

import 'report_constants.dart';

class ReportFormatter {
  ReportFormatter._();

  // 1234567.5 -> "1,234,567.50"
  static String formatAmount(num value, {bool decimals = true}) {
    final isNegative = value < 0;
    final absValue = value.abs();

    final fixed = absValue.toStringAsFixed(decimals ? 2 : 0);
    final parts = fixed.split('.');

    final wholePart = parts[0];
    final decimalPart = parts.length > 1 ? parts[1] : null;

    final buffer = StringBuffer();
    for (int i = 0; i < wholePart.length; i++) {
      final posFromRight = wholePart.length - i;
      buffer.write(wholePart[i]);
      if (posFromRight > 1 && posFromRight % 3 == 1) {
        buffer.write(',');
      }
    }

    final result = decimalPart != null
        ? '${buffer.toString()}.$decimalPart'
        : buffer.toString();

    return isNegative ? '-$result' : result;
  }

  // 1234567.5 -> "TZS 1,234,567.50"
  static String formatCurrency(num value, {bool decimals = true}) {
    return '${ReportConstants.currencySymbol} '
        '${formatAmount(value, decimals: decimals)}';
  }

  // Kuonyesha amount na rangi/ishara (mfano kwenye discrepancy/net movement)
  // "+ TZS 5,000.00" au "- TZS 5,000.00"
  static String formatSignedCurrency(num value) {
    final sign = value > 0
        ? '+ '
        : value < 0
            ? '- '
            : '';
    return '$sign${formatCurrency(value.abs())}';
  }

  // 0.155 -> "15.5%"   (tumia kama tayari ni fraction, si namba ya asilimia)
  static String formatPercentage(num fraction, {int decimalPlaces = 1}) {
    final percentage = fraction * 100;
    return '${percentage.toStringAsFixed(decimalPlaces)}%';
  }

  // DateTime -> "18/07/2026"
  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d/$m/$y';
  }

  // DateTime -> "18/07/2026 14:30"
  static String formatDateTime(DateTime? date) {
    if (date == null) return '-';
    final datePart = formatDate(date);
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$datePart $h:$min';
  }

  // DateTime -> "yyyy-MM-dd" (kwa kutuma kwenda backend, sawa na
  // ReportFilterModel._formatDate - imetolewa hapa pia kama unahitaji
  // kuformat tarehe mahali pengine nje ya filter)
  static String formatDateForApi(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  // Inasaidia kuonyesha "Leo", "Jana", au tarehe kamili - inafaa kwenye
  // report list ya records za siku kadhaa
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Leo';
    if (diff == 1) return 'Jana';
    return formatDate(date);
  }
}