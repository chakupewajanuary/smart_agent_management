// lib/report/widgets/report_card.dart
//
// Card ya jumla (generic) kwa row moja ya report yoyote (Transaction,
// Expense, Cash & Float record, n.k). Badala ya kuandika Card tofauti
// kwa kila report, page husika inapitisha fields zinazohitajika hapa.
//
// SIGNATURE ELEMENT: mstari mwembamba wa rangi upande wa kushoto
// (left-accent border, 4px) unaoashiria status/network - hii ndiyo
// inayotofautisha muonekano wa moduli hii na Card+CircleAvatar ya
// kawaida (kama AuditLogCard).

import 'package:flutter/material.dart';
import '../utils/report_constants.dart';

class ReportListCard extends StatelessWidget {
  // Kichwa cha juu (mfano jina la mteja, aina ya expense)
  final String title;

  // Mstari wa pili (mfano network + phone, au module name)
  final String? subtitle;

  // Maandishi ya tatu, ya maelezo zaidi (mfano description, reference)
  final String? description;

  // Nambari kuu ya kuonyesha upande wa kulia juu (mfano amount)
  final String? trailingValue;
  final Color? trailingValueColor;

  // Badge ndogo ya status (mfano "approved", "pending", "Vodacom")
  final String? badgeText;
  final Color badgeColor;

  final IconData leadingIcon;
  final Color leadingColor;

  // Footer: icon + text ya kushoto (mfano performed_by) na kulia (mfano tarehe)
  final IconData? footerLeftIcon;
  final String? footerLeftText;
  final IconData? footerRightIcon;
  final String? footerRightText;

  final VoidCallback? onTap;

  const ReportListCard({
    super.key,
    required this.title,
    this.subtitle,
    this.description,
    this.trailingValue,
    this.trailingValueColor,
    this.badgeText,
    this.badgeColor = ReportConstants.textSecondary,
    required this.leadingIcon,
    this.leadingColor = ReportConstants.primary,
    this.footerLeftIcon,
    this.footerLeftText,
    this.footerRightIcon,
    this.footerRightText,
    this.onTap,
    Color? accentColor,
  }) : accentColor = accentColor ?? leadingColor;

  // Rangi ya signature accent bar upande wa kushoto. Defaults kwa
  // leadingColor kama hakuna kitu maalum kilichowekwa (mfano status
  // ya card - approved/pending/rejected).
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: ReportConstants.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border(
          left: BorderSide(
            color: accentColor,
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
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: leadingColor.withOpacity(.15),
                  child: Icon(leadingIcon, color: leadingColor),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                          if (trailingValue != null)
                            Text(
                              trailingValue!,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: trailingValueColor ??
                                    ReportConstants.textPrimary,
                              ),
                            ),
                        ],
                      ),

                      if (subtitle != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          subtitle!,
                          style: const TextStyle(
                            color: ReportConstants.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],

                      if (badgeText != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withOpacity(.15),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            badgeText!,
                            style: TextStyle(
                              color: badgeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],

                      if (description != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ReportConstants.textSecondary,
                          ),
                        ),
                      ],

                      if (footerLeftText != null ||
                          footerRightText != null) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            if (footerLeftText != null) ...[
                              Icon(
                                footerLeftIcon ?? Icons.person,
                                size: 16,
                                color: ReportConstants.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  footerLeftText!,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: ReportConstants.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],

                            if (footerRightText != null) ...[
                              const SizedBox(width: 10),
                              Icon(
                                footerRightIcon ?? Icons.schedule,
                                size: 16,
                                color: ReportConstants.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                footerRightText!,
                                style: const TextStyle(
                                  color: ReportConstants.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                if (onTap != null)
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: ReportConstants.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}