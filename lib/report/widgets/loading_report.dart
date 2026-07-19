// lib/report/widgets/loading_report.dart
//
// Loading state ya pamoja kwa reports zote wakati zinasubiri response
// kutoka backend.

import 'package:flutter/material.dart';
import '../utils/report_constants.dart';

class LoadingReport extends StatelessWidget {
  final String message;

  const LoadingReport({
    super.key,
    this.message = 'Inapakia report...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: ReportConstants.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// Skeleton placeholder ya card moja - inatumika ndani ya list kabla
// data halisi haijafika (shimmer-lite, bila package ya nje)
class LoadingReportCard extends StatelessWidget {
  const LoadingReportCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      elevation: 0,
      color: ReportConstants.canvasBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(radius: 24, backgroundColor: ReportConstants.canvasBackground),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: 140,
                    color: ReportConstants.canvasBackground,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 12,
                    width: 100,
                    color: ReportConstants.canvasBackground,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}