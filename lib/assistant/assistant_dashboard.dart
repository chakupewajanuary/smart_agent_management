import 'package:flutter/material.dart';
import '../audit_log/pages/audit_log_detail_page.dart';
import '../expenses/expense_menu_page.dart';
import '../reconcile_day/close_day_page.dart';
import '../screens/login_screen.dart';
import 'accounts_agent/assitant_agent_accounts.dart';
import '../notification/notification_page.dart';
import '../services/notification_service.dart';
import '../audit_log/pages/audit_log_page.dart';
import '../dashboard/models/assistant_dashboard_model.dart';
import '../dashboard/services/dashboard_service.dart';
import '../report/pages/dashboard_summary_page.dart';

class AssistantDashboard extends StatefulWidget {
  final String token;
  final String userName;

  const AssistantDashboard({
    super.key,
    required this.token,
    required this.userName,
  });

  @override
  State<AssistantDashboard> createState() => _AssistantDashboardState();
}

class _AssistantDashboardState extends State<AssistantDashboard> {
  final DashboardService _dashboardService = DashboardService();

  AssistantDashboardModel? dashboard;

  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      final data = await _dashboardService.getAssistantDashboard(widget.token);

      setState(() {
        dashboard = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return "Good Morning";
    } else if (hour >= 12 && hour < 17) {
      return "Good Afternoon";
    } else if (hour >= 17 && hour < 21) {
      return "Good Evening";
    } else {
      return "Good Night";
    }
  }

  // widget for quick action or navigation
  Widget buildQuickAction({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(.15),
        child: Icon(icon, color: color),
      ),

      title: Text(title),

      trailing: const Icon(Icons.arrow_forward_ios, size: 16),

      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.orange,
        title: const Text(
          "Assistant Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          FutureBuilder(
            future: NotificationService().getNotifications(token: widget.token),

            builder: (context, snapshot) {
              int unread = 0;

              if (snapshot.hasData) {
                unread = snapshot.data!.where((e) => !e.isRead).length;
              }

              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications, color: Colors.white),

                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NotificationPage(token: widget.token),
                        ),
                      );
                    },
                  ),

                  if (unread > 0)
                    Positioned(
                      right: 6,

                      top: 6,

                      child: Container(
                        padding: const EdgeInsets.all(4),

                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),

                        child: Text(
                          unread.toString(),

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  SizedBox(width: 8),
                ],
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff0A2F35),

        foregroundColor: Colors.white,

        child: const Icon(Icons.add),

        onPressed: () {
          showModalBottomSheet(
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),

            builder: (context) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Quick Actions",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      buildQuickAction(
                        icon: Icons.receipt_long,
                        title: "Add Expense",
                        color: Colors.deepOrange,
                        onTap: () {
                          Navigator.pop(context);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ExpenseMenuPage(
                                token: widget.token,
                                role: "assistant",
                              ),
                            ),
                          );
                        },
                      ),

                      buildQuickAction(
                        icon: Icons.wifi,
                        title: "Network && Transactions",
                        color: Colors.blue,
                        onTap: () {
                          Navigator.pop(context);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AssitantAgentAccounts(token: widget.token),
                            ),
                          );
                        },
                      ),
                      buildQuickAction(
                        icon: Icons.bar_chart,
                        title: "View Reports",
                        color: Colors.deepPurple,
                        onTap: () {
                          Navigator.pop(context);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DashboardSummaryPage(token: widget.token),
                            ),
                          );
                        },
                      ),

                      buildQuickAction(
                        icon: Icons.lock_clock,
                        title: "Close Day && Manage",
                        color: Colors.red,
                        onTap: () {
                          Navigator.pop(context);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CloseDayPage(
                                token: widget.token,
                                userName: widget.userName,
                                role: "assistant",
                              ),
                            ),
                          );
                        },
                      ),
                      buildQuickAction(
                        icon: Icons.history,
                        title: "Audit Logs",
                        color: Colors.green,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AuditLogPage(
                                token: widget.token,
                                role: "assistant",
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      // notification
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : dashboard == null
          ? const Center(child: Text("Failed to load dashboard"))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),

              child: Column(
                children: [
                  // HEADER CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xffF57C00), Color(0xffFFA726)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withOpacity(.35),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),

                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.25),
                            shape: BoxShape.circle,
                          ),
                          child: const CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.badge,
                              color: Color(0xffF57C00),
                              size: 35,
                            ),
                          ),
                        ),

                        const SizedBox(width: 16),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${getGreeting()}, Welcome Back 👋",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                widget.userName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Row(
                                children: [
                                  const Icon(
                                    Icons.today,
                                    size: 16,
                                    color: Colors.white70,
                                  ),

                                  const SizedBox(width: 6),

                                  Text(
                                    DateTime.now().toString().substring(0, 10),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.logout,
                                      color: Colors.white,
                                    ),

                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const LoginPage(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        "Today's Performance",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    height: 165,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 4,
                      separatorBuilder: (_, __) => const SizedBox(width: 15),
                      itemBuilder: (context, index) {
                        switch (index) {
                          case 0:
                            return SizedBox(
                              width: 180,
                              child: StatisticCard(
                                title: "Transactions",
                                value: dashboard!.todayPerformance.transactions
                                    .toString(),
                                icon: Icons.swap_horiz,
                                color: Colors.blue,
                              ),
                            );

                          case 1:
                            return SizedBox(
                              width: 180,
                              child: StatisticCard(
                                title: "Revenue",
                                value:
                                    "TZS ${dashboard!.todayPerformance.revenue.toStringAsFixed(0)}",
                                icon: Icons.payments,
                                color: Colors.green,
                              ),
                            );

                          case 2:
                            return SizedBox(
                              width: 180,
                              child: StatisticCard(
                                title: "Commission",
                                value:
                                    "TZS ${dashboard!.todayPerformance.commission.toStringAsFixed(0)}",
                                icon: Icons.monetization_on,
                                color: Colors.orange,
                              ),
                            );

                          default:
                            return SizedBox(
                              width: 180,
                              child: StatisticCard(
                                title: "Profit",
                                value:
                                    "TZS ${dashboard!.todayPerformance.profit.toStringAsFixed(0)}",
                                icon: Icons.trending_up,
                                color: Colors.purple,
                              ),
                            );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 30),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Work Status",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Container(
                    padding: const EdgeInsets.all(18),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(20),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.05),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),

                    child: Column(
                      children: [
                        StatusTile(
                          icon: Icons.account_balance_wallet,
                          color: Colors.deepPurple,
                          title: "Available Float",
                          value:
                              "TZS ${dashboard!.workStatus.availableFloat.toStringAsFixed(0)}",
                        ),

                        const Divider(),

                        StatusTile(
                          icon: Icons.pending_actions,
                          color: Colors.orange,
                          title: "Pending Expenses",
                          value: dashboard!.workStatus.pendingExpenses
                              .toString(),
                        ),

                        const Divider(),

                        StatusTile(
                          icon: Icons.check_circle,
                          color: Colors.green,
                          title: "Approved Expenses",
                          value: dashboard!.workStatus.approvedExpenses
                              .toString(),
                        ),

                        const Divider(),

                        StatusTile(
                          icon: Icons.cancel,
                          color: Colors.red,
                          title: "Rejected Expenses",
                          value: dashboard!.workStatus.rejectedExpenses
                              .toString(),
                        ),

                        const Divider(),

                        StatusTile(
                          icon: Icons.notifications,
                          color: Colors.blue,
                          title: "Notifications",
                          value: dashboard!.workStatus.notifications.toString(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Expense Summary",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),

                  SizedBox(
                    height: 165,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 4,
                      separatorBuilder: (_, __) => const SizedBox(width: 15),
                      itemBuilder: (context, index) {
                        switch (index) {
                          case 0:
                            return SizedBox(
                              width: 180,
                              child: StatisticCard(
                                title: "Pending",
                                value:
                                    "TZS ${dashboard!.expenseSummary.pendingAmount.toStringAsFixed(0)}",
                                icon: Icons.pending_actions,
                                color: Colors.orange,
                              ),
                            );

                          case 1:
                            return SizedBox(
                              width: 180,
                              child: StatisticCard(
                                title: "Approved",
                                value:
                                    "TZS ${dashboard!.expenseSummary.approvedAmount.toStringAsFixed(0)}",
                                icon: Icons.check_circle,
                                color: Colors.green,
                              ),
                            );

                          case 2:
                            return SizedBox(
                              width: 180,
                              child: StatisticCard(
                                title: "Rejected",
                                value:
                                    "TZS ${dashboard!.expenseSummary.rejectedAmount.toStringAsFixed(0)}",
                                icon: Icons.cancel,
                                color: Colors.red,
                              ),
                            );

                          default:
                            return SizedBox(
                              width: 180,
                              child: StatisticCard(
                                title: "Today",
                                value:
                                    "TZS ${dashboard!.expenseSummary.todayAmount.toStringAsFixed(0)}",
                                icon: Icons.receipt_long,
                                color: Colors.deepPurple,
                              ),
                            );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 30),

                  const SizedBox(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Recent Activities",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AuditLogPage(
                                token: widget.token,
                                role: "agent",
                              ),
                            ),
                          );
                        },
                        child: const Text("View All"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),
                  ...dashboard!.recentActivities.map((activity) {
                    return ActivityCard(
                      color: Color(
                        int.parse(activity.color.replaceFirst("#", "0xff")),
                      ),

                      icon: _getActivityIcon(activity.icon),

                      title: activity.title,

                      role: activity.role,

                      module: activity.module,

                      description: activity.description,

                      subtitle: "${activity.user} • ${activity.createdAt}",

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AuditLogDetailPage(
                              token: widget.token,
                              auditId: activity.id,
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ],
              ),
            ),
    );
  }
}

// statistic card
class StatisticCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatisticCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(.15),
            child: Icon(icon, color: color),
          ),

          const Spacer(),

          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 5),

          Text(title, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}

class StatusTile extends StatelessWidget {
  final IconData icon;

  final Color color;

  final String title;

  final String value;

  const StatusTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),

      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(.12),

            child: Icon(icon, color: color, size: 22),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),

          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class ActivityCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String role;
  final String module;
  final String description;
  final String subtitle;
  final VoidCallback onTap;

  const ActivityCard({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.role,
    required this.module,
    required this.description,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 14),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(15),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withOpacity(.15),

                child: Icon(icon, color: color),
              ),

              const SizedBox(width: 15),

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
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),

                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),

                          child: Text(
                            module,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Icon(
                          role == "assistant" ? Icons.badge : Icons.person,
                          size: 15,
                          color: Colors.grey,
                        ),

                        const SizedBox(width: 5),

                        Text(
                          role == "assistant" ? "Assistant" : "Agent",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(width: 6),

                        Expanded(
                          child: Text(
                            "• $subtitle",
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),

      onTap: onTap,

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(22),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),

              child: Icon(icon, size: 38, color: color),
            ),

            const SizedBox(height: 15),

            Text(
              title,
              textAlign: TextAlign.center,

              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _getActivityIcon(String icon) {
  switch (icon) {
    case "login":
      return Icons.login;

    case "logout":
      return Icons.logout;

    case "delete":
      return Icons.delete;

    case "edit":
      return Icons.edit;

    case "verified":
      return Icons.verified;

    case "cancel":
      return Icons.cancel;

    case "receipt_long":
      return Icons.receipt_long;

    case "swap_horiz":
      return Icons.swap_horiz;

    case "people":
      return Icons.people;

    case "account_balance_wallet":
      return Icons.account_balance_wallet;

    default:
      return Icons.history;
  }
}
