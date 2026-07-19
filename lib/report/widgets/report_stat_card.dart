// lib/report/widgets/report_stat_card.dart
//
// Card ndogo ya "stat" kwa ajili ya Dashboard Summary grid (total
// transactions, total revenue, total commission, n.k). Inatumia
// signature left-accent border sawa na ReportListCard, kwa palette
// rasmi ya brand.

import 'package:flutter/material.dart';
import '../utils/report_constants.dart';

class ReportStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const ReportStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ReportConstants.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border(
          left: BorderSide(
            color: color,
            width: ReportConstants.cardAccentWidth,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: color.withOpacity(.15),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    const Spacer(),
                    if (onTap != null)
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: ReportConstants.textSecondary,
                      ),
                  ],
                ),

                const SizedBox(height: 14),

                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: ReportConstants.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                Text(
                  label,
                  style: const TextStyle(
                    color: ReportConstants.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Grid ya kuonyesha stat cards kadhaa kwa pamoja (2 kwa row) - inatumika
// moja kwa moja kwenye dashboard_summary_page.dart
class ReportStatGrid extends StatelessWidget {
  final List<ReportStatCard> cards;

  const ReportStatGrid({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      itemCount: cards.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
      ),
      itemBuilder: (context, index) => cards[index],
    );
  }
}