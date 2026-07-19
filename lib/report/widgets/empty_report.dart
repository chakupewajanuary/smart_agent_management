// lib/report/widgets/empty_report.dart
//
// Inaonyeshwa pale report haina data (baada ya filter au kwa default).

import 'package:flutter/material.dart';
import '../utils/report_constants.dart';

class EmptyReport extends StatelessWidget {
  final String message;
  final IconData icon;

  const EmptyReport({
    super.key,
    this.message = 'Hakuna data ya kuonyesha',
    this.icon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: ReportConstants.textSecondary),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ReportConstants.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}