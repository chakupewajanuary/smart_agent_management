import 'package:flutter/material.dart';

import '../models/audit_log_model.dart';
import '../services/audit_log_service.dart';
import 'audit_log_detail_page.dart';

class AuditLogPage extends StatefulWidget {
  final String token;
  final String role;

  const AuditLogPage({super.key, required this.token, required this.role});

  @override
  State<AuditLogPage> createState() => _AuditLogPageState();
}

class _AuditLogPageState extends State<AuditLogPage> {
  final AuditLogService _service = AuditLogService();

  final TextEditingController _searchController = TextEditingController();

  List<AuditLogModel> auditLogs = [];

  List<AuditLogModel> filteredLogs = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    loadAuditLogs();

    _searchController.addListener(searchLogs);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadAuditLogs() async {
    setState(() {
      isLoading = true;
    });

    try {
      final logs = await _service.getAuditLogs(widget.token);

      setState(() {
        auditLogs = logs;
        filteredLogs = logs;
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

  void searchLogs() {
    final keyword = _searchController.text.toLowerCase();

    setState(() {
      filteredLogs = auditLogs.where((log) {
        return log.action.toLowerCase().contains(keyword) ||
            log.moduleName.toLowerCase().contains(keyword) ||
            (log.description ?? '').toLowerCase().contains(keyword) ||
            log.fullname.toLowerCase().contains(keyword);
      }).toList();
    });
  }

  Future<void> refreshLogs() async {
    await loadAuditLogs();
  }

  Future<void> deleteLog(int id) async {
    final deleted = await _service.deleteAuditLog(widget.token, id);

    if (deleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Audit log deleted successfully.")),
      );

      loadAuditLogs();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to delete audit log.")),
      );
    }
  }

  Future<void> clearAllLogs() async {
    final deleted = await _service.clearAuditLogs(widget.token);

    if (deleted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("All audit logs deleted.")));

      loadAuditLogs();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Unable to clear logs.")));
    }
  }

  Color actionColor(String action) {
    switch (action.toUpperCase()) {
      case "LOGIN":
        return Colors.green;

      case "LOGOUT":
        return Colors.orange;

      case "DELETE":
        return Colors.red;

      case "UPDATE":
        return Colors.blue;

      case "CREATE":
        return Colors.teal;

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

      case "DELETE":
        return Icons.delete;

      case "UPDATE":
        return Icons.edit;

      case "CREATE":
        return Icons.add_circle;

      default:
        return Icons.history;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Audit Logs"),
        centerTitle: true,
        backgroundColor: const Color(0xff0A2F35),
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: refreshLogs, icon: const Icon(Icons.refresh)),

          if (widget.role == "admin")
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == "clear") {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Clear Audit Logs"),
                      content: const Text(
                        "Delete every audit log from the system?",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            Navigator.pop(context);
                            await clearAllLogs();
                          },
                          child: const Text("Delete"),
                        ),
                      ],
                    ),
                  );
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: "clear",
                  child: Row(
                    children: [
                      Icon(Icons.delete_forever),
                      SizedBox(width: 10),
                      Text("Clear All"),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search audit logs...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredLogs.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, size: 70, color: Colors.grey),
                        SizedBox(height: 15),
                        Text(
                          "No audit logs found",
                          style: TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: refreshLogs,
                    child: ListView.builder(
                      itemCount: filteredLogs.length,
                      itemBuilder: (context, index) {
                        final log = filteredLogs[index];

                        return Dismissible(
                          key: ValueKey(log.id),

                          direction: widget.role == "assistant"
                              ? DismissDirection.none
                              : DismissDirection.endToStart,

                          confirmDismiss: (_) async {
                            return await showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text("Delete Audit Log"),
                                content: const Text("Delete this audit log?"),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context, false);
                                    },
                                    child: const Text("Cancel"),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context, true);
                                    },
                                    child: const Text("Delete"),
                                  ),
                                ],
                              ),
                            );
                          },

                          onDismissed: (_) {
                            deleteLog(log.id);
                          },

                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 25),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),

                          child: Card(
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),

                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: actionColor(log.action),
                                child: Icon(
                                  actionIcon(log.action),
                                  color: Colors.white,
                                ),
                              ),

                              title: Text(
                                log.action,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 5),

                                  Text(log.description ?? ''),

                                  const SizedBox(height: 5),

                                  Text(
                                    log.moduleName,
                                    style: const TextStyle(color: Colors.grey),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    log.fullname,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),

                              trailing: const Icon(Icons.keyboard_arrow_right),

                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AuditLogDetailPage(
                                      token: widget.token,
                                      auditId: log.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
