import 'package:flutter/material.dart';
import 'package:smart_agent_management/agent/network_manage/manage_network.dart';
import '../expenses/expense_menu_page.dart';
import '../reconcile_day/close_day_page.dart';
import '../screens/login_screen.dart';
import 'manage_assistant/assistant_manage.dart';
import '../notification/notification_page.dart';
import '../services/notification_service.dart';
import '../audit_log/pages/audit_log_page.dart';
import '../dashboard/models/agent_dashboard_model.dart';
import '../dashboard/services/dashboard_service.dart';
import '../dashboard/widgets/statistic_card.dart';
import '../dashboard/widgets/activity_card.dart';
import '../audit_log/pages/audit_log_detail_page.dart';
import '../report/pages/dashboard_summary_page.dart';

class AgentDashboard extends StatefulWidget {
  final String token;
  final String userName;

  const AgentDashboard({
    super.key,
    required this.token,
    required this.userName,
  });

  @override
  State<AgentDashboard> createState() => _AgentDashboardState();
}

class _AgentDashboardState extends State<AgentDashboard> {
  @override
  void initState() {
    super.initState();

    loadDashboard();
  }

  // load dashboard summary data
  Future<void> loadDashboard() async {
    setState(() {
      isLoadingDashboard = true;
    });

    try {
      final data = await _dashboardService.getDashboardSummary(widget.token);

      setState(() {
        dashboard = data;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() {
      isLoadingDashboard = false;
    });
  }

  // refresh function
  Future<void> refreshDashboard() async {
    await loadDashboard();
  }

  // summary variable
  final DashboardService _dashboardService = DashboardService();

  DashboardModel? dashboard;

  bool isLoadingDashboard = true;
  // Return greeting based on current time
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
        backgroundColor: const Color(0xff0A2F35),
        elevation: 0,
        centerTitle: false,

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              getGreeting(),
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),

            Text(
              widget.userName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),

        actions: [
          // IconButton(
          //   icon: const Icon(Icons.search, color: Colors.white),
          //   onPressed: () {},
          // ),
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
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                    ),

                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NotificationPage(token: widget.token),
                        ),
                      );

                      setState(() {});
                    },
                  ),

                  // Unread notification badge
                  if (unread > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: IgnorePointer(
                        child: Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            unread > 99 ? "99+" : unread.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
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
                        icon: Icons.wifi,
                        title: "Add Network && Manage",
                        color: Colors.blue,
                        onTap: () {
                          Navigator.pop(context);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NetworkPage(token: widget.token),
                            ),
                          );
                        },
                      ),

                      buildQuickAction(
                        icon: Icons.receipt_long,
                        title: "Add Expense && Manage",
                        color: Colors.deepOrange,
                        onTap: () {
                          Navigator.pop(context);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ExpenseMenuPage(
                                token: widget.token,
                                role: "agent",
                              ),
                            ),
                          );
                        },
                      ),

                      buildQuickAction(
                        icon: Icons.people,
                        title: "Add Assistant && Manage",
                        color: Colors.green,
                        onTap: () {
                          Navigator.pop(context);

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddAssistant(
                                token: widget.token,
                                agentName: widget.userName,
                              ),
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
                                role: "agent",
                              ),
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
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      body: isLoadingDashboard
          ? const Center(child: CircularProgressIndicator())
          : dashboard == null
          ? const Center(child: Text("Dashboard data not loaded"))
          : RefreshIndicator(
              onRefresh: refreshDashboard,

              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),

                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),

                child: Column(
                  children: [
                    // Welcome card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 18,
                      ),

                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xff0A2F35), Color(0xff14515C)],
                        ),

                        borderRadius: BorderRadius.circular(25),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(.15),
                            blurRadius: 18,
                            spreadRadius: 1,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),

                      child: Column(
                        children: [
                          Row(
                            children: [
                              Stack(
                                children: [
                                  const CircleAvatar(
                                    radius: 35,
                                    backgroundColor: Colors.white,
                                    child: Icon(
                                      Icons.person,
                                      size: 40,
                                      color: Color(0xff0A2F35),
                                    ),
                                  ),

                                  Positioned(
                                    right: 2,
                                    bottom: 2,

                                    child: Container(
                                      width: 15,
                                      height: 15,

                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(width: 15),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      getGreeting(),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      widget.userName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    Row(
                                      children: const [
                                        Icon(
                                          Icons.verified,
                                          size: 18,
                                          color: Colors.amber,
                                        ),

                                        SizedBox(width: 6),

                                        Text(
                                          "Active Agent",
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LoginPage(),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.logout,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 12,
                            ),

                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.12),
                              borderRadius: BorderRadius.circular(15),
                            ),

                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  color: Colors.white,
                                  size: 18,
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: Text(
                                    DateTime.now().toString().substring(0, 10),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),

                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20),
                                  ),

                                  child: const Text(
                                    "ONLINE",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Today Performance",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        Expanded(
                          child: StatisticCard(
                            title: "Transactions",
                            value: dashboard!.todayPerformance.transactions
                                .toString(),
                            icon: Icons.swap_horiz,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatisticCard(
                            title: "Transaction Volume",
                            value: dashboard!.todayPerformance.transactionVolume
                                .toString(),
                            icon: Icons.swap_horiz,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatisticCard(
                            title: "Gross Revenue",
                            value:
                                "TZS ${dashboard!.todayPerformance.revenue.toStringAsFixed(2)}",
                            icon: Icons.trending_up,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: StatisticCard(
                            title: "Commission",
                            value:
                                "TZS ${dashboard!.todayPerformance.commission.toStringAsFixed(2)}",
                            icon: Icons.payments,
                            color: Colors.indigo,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatisticCard(
                            title: "VAT",
                            value:
                                "TZS ${dashboard!.todayPerformance.todayVat.toStringAsFixed(2)}",
                            icon: Icons.payments,
                            color: Colors.indigo,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatisticCard(
                            title: "Expenses",
                            value:
                                "TZS ${dashboard!.todayPerformance.expenses.toStringAsFixed(2)}",
                            icon: Icons.money_off,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: StatisticCard(
                            title: "Today's Profit",
                            value:
                                "TZS ${dashboard!.todayPerformance.profit.toStringAsFixed(2)}",
                            icon: dashboard!.todayPerformance.profit >= 0
                                ? Icons.arrow_circle_up
                                : Icons.arrow_circle_down,
                            color: dashboard!.todayPerformance.profit >= 0
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        const Expanded(child: SizedBox()),
                      ],
                    ),

                    const SizedBox(height: 30),

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Business Overview Status",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        Expanded(
                          child: StatisticCard(
                            title: "Cash",
                            value:
                                "TZS ${dashboard!.businessStatus.cash.toStringAsFixed(2)}",
                            icon: Icons.payments,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatisticCard(
                            title: "Float",
                            value:
                                "TZS ${dashboard!.businessStatus.floatBalance.toStringAsFixed(2)}",
                            icon: Icons.account_balance_wallet,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: StatisticCard(
                            title: "Capital",
                            value:
                                "TZS ${dashboard!.businessStatus.capital.toStringAsFixed(2)}",
                            icon: Icons.savings,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatisticCard(
                            title: "Assistants",
                            value: dashboard!.businessStatus.assistants
                                .toString(),
                            icon: Icons.people,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: StatisticCard(
                            title: "Notifications",
                            value: dashboard!.businessStatus.notifications
                                .toString(),
                            icon: Icons.notifications_active,
                            color: Colors.red,
                          ),
                        ),
                        const Expanded(child: SizedBox()),
                      ],
                    ),

                    const SizedBox(height: 30),

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Business Weekly Performance",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        Expanded(
                          child: StatisticCard(
                            title: "Transactions",
                            value: dashboard!.weeklyPerformance.transactions
                                .toString(),
                            icon: Icons.swap_horiz,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatisticCard(
                            title: "Revenue",
                            value:
                                "TZS ${dashboard!.weeklyPerformance.revenue.toStringAsFixed(2)}",
                            icon: Icons.trending_up,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: StatisticCard(
                            title: "Commission",
                            value:
                                "TZS ${dashboard!.weeklyPerformance.commission.toStringAsFixed(2)}",
                            icon: Icons.payments,
                            color: Colors.indigo,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatisticCard(
                            title: "Profit",
                            value:
                                "TZS ${dashboard!.weeklyPerformance.profit.toStringAsFixed(2)}",
                            icon: Icons.show_chart,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Financial Summary",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        Expanded(
                          child: StatisticCard(
                            title: "Revenue",
                            value:
                                "TZS ${dashboard!.financialSummary.revenue.toStringAsFixed(2)}",
                            icon: Icons.trending_up,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatisticCard(
                            title: "Commission",
                            value:
                                "TZS ${dashboard!.financialSummary.commission.toStringAsFixed(2)}",
                            icon: Icons.payments,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: StatisticCard(
                            title: "Expenses",
                            value:
                                "TZS ${dashboard!.financialSummary.expenses.toStringAsFixed(2)}",
                            icon: Icons.money_off,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatisticCard(
                            title: "Profit",
                            value:
                                "TZS ${dashboard!.financialSummary.profit.toStringAsFixed(2)}",
                            icon: dashboard!.financialSummary.profit >= 0
                                ? Icons.arrow_circle_up
                                : Icons.arrow_circle_down,
                            color: dashboard!.financialSummary.profit >= 0
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),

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
                        subtitle:
                            "${activity.role == "assistant" ? "👨‍💼 Assistant" : "👤 Agent"} • ${activity.user} • ${activity.createdAt}",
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

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }
}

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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color.withOpacity(.12),
                child: Icon(icon, color: color),
              ),
              Icon(Icons.trending_up, size: 18, color: color.withOpacity(.7)),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          Text(
            title,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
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
  final String subtitle;
  final VoidCallback onTap;

  const ActivityCard({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.role,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),

      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: role == "assistant"
              ? Colors.orange.shade100
              : Colors.blue.shade100,
          child: Icon(
            icon,
            color: role == "assistant"
                ? Colors.orange.shade800
                : Colors.blue.shade800,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: role == "assistant"
                ? Colors.orange.shade800
                : Colors.blue.shade800,
          ),
        ),

        subtitle: Text(subtitle),

        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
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
