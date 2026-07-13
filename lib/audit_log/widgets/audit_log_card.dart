import 'package:flutter/material.dart';

import '../models/audit_log_model.dart';

class AuditLogCard extends StatelessWidget {
  final AuditLogModel auditLog;
  final VoidCallback? onTap;

  const AuditLogCard({super.key, required this.auditLog, this.onTap});

  Color _actionColor(String action) {
    switch (action.toUpperCase()) {
      case "LOGIN":
        return Colors.green;

      case "LOGOUT":
        return Colors.orange;

      case "CREATE":
        return Colors.blue;

      case "UPDATE":
        return Colors.amber.shade700;

      case "DELETE":
        return Colors.red;

      case "REVERSE":
        return Colors.deepOrange;

      case "APPROVE":
        return Colors.teal;

      case "REJECT":
        return Colors.redAccent;

      default:
        return Colors.grey;
    }
  }

  IconData _actionIcon(String action) {
    switch (action.toUpperCase()) {
      case "LOGIN":
        return Icons.login;

      case "LOGOUT":
        return Icons.logout;

      case "CREATE":
        return Icons.add_circle;

      case "UPDATE":
        return Icons.edit;

      case "DELETE":
        return Icons.delete;

      case "REVERSE":
        return Icons.restart_alt;

      case "APPROVE":
        return Icons.check_circle;

      case "REJECT":
        return Icons.cancel;

      default:
        return Icons.history;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _actionColor(auditLog.action);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withOpacity(.15),
                child: Icon(_actionIcon(auditLog.action), color: color),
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
                            auditLog.fullname,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(.15),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            auditLog.action,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      auditLog.moduleName,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      auditLog.description ?? "No description available",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Icon(
                          Icons.public,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),

                        const SizedBox(width: 4),

                        Expanded(
                          child: Text(
                            auditLog.ipAddress ?? "Unknown IP",
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Icon(
                          Icons.schedule,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),

                        const SizedBox(width: 4),

                        Text(
                          auditLog.createdAt,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
