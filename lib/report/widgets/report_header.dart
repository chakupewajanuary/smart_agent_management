// lib/report/widgets/report_header.dart
//
// Header ya juu kwenye kila report page: title, maelezo mafupi, na
// button ya kufungua filter_dialog. Inaonyesha badge ndogo kama filter
// tayari inatumika (ili mtumiaji ajue data anayoiona imefilter).

import 'package:flutter/material.dart';
import '../utils/report_constants.dart';

class ReportHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isFilterActive;
  final VoidCallback onFilterTap;
  final VoidCallback? onExportTap;

  const ReportHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.isFilterActive = false,
    required this.onFilterTap,
    this.onExportTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 13,
                      color: ReportConstants.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),

          if (onExportTap != null)
            IconButton(
              onPressed: onExportTap,
              icon: const Icon(Icons.ios_share),
              tooltip: 'Export',
            ),

          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: onFilterTap,
                icon: const Icon(Icons.filter_list),
                tooltip: 'Filter',
              ),
              if (isFilterActive)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: ReportConstants.danger,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}