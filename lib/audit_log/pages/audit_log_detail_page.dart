import 'package:flutter/material.dart';

import '../models/audit_log_model.dart';
import '../services/audit_log_service.dart';

class AuditLogDetailPage extends StatefulWidget {
  final String token;
  final int auditId;

  const AuditLogDetailPage({
    super.key,
    required this.token,
    required this.auditId,
  });

  @override
  State<AuditLogDetailPage> createState() => _AuditLogDetailPageState();
}

class _AuditLogDetailPageState extends State<AuditLogDetailPage> {
  final AuditLogService _service = AuditLogService();

  AuditLogModel? auditLog;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAuditLog();
  }

  Future<void> loadAuditLog() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await _service.getAuditLog(widget.token, widget.auditId);

      setState(() {
        auditLog = data;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() {
      isLoading = false;
    });
  }

  Color actionColor(String action) {
    switch (action.toUpperCase()) {
      case "LOGIN":
        return Colors.green;

      case "LOGOUT":
        return Colors.orange;

      case "CREATE":
        return Colors.teal;

      case "UPDATE":
        return Colors.blue;

      case "DELETE":
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  IconData actionIcon(String action) {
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

      default:
        return Icons.history;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Audit Log Details"),
        centerTitle: true,
        backgroundColor: const Color(0xff0A2F35),
        foregroundColor: Colors.white,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : auditLog == null
          ? const Center(child: Text("Audit log not found"))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: actionColor(auditLog!.action),
                    child: Icon(
                      actionIcon(auditLog!.action),
                      size: 38,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    auditLog!.action,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          buildRow(
                            Icons.person,
                            "Performed By",
                            auditLog!.fullname ,
                          ),

                          const Divider(),

                          buildRow(
                            Icons.folder,
                            "Module",
                            auditLog!.moduleName,
                          ),

                          const Divider(),

                          buildRow(
                            Icons.public,
                            "IP Address",
                            auditLog!.ipAddress ?? '',
                          ),

                          const Divider(),

                          buildRow(
                            Icons.calendar_today,
                            "Created",
                            auditLog!.createdAt,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Description",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),

                          const SizedBox(height: 15),

                          Text(
                            auditLog!.description ?? '',
                            style: const TextStyle(fontSize: 15, height: 1.6),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget buildRow(IconData icon, String title, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xff0A2F35)),

          const SizedBox(width: 15),

          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),

          Expanded(
            flex: 3,
            child: Text(value ?? "-", style: const TextStyle(fontSize: 15)),
          ),
        ],
      ),
    );
  }
}
