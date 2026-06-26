import 'package:flutter/material.dart';
import '../expenses/expense_menu_page.dart';
import '../reconcile_day/close_day_page.dart';
import 'accounts_agent/assitant_agent_accounts.dart';

class AssistantDashboard extends StatelessWidget {
  final String token;
  final String userName;

  const AssistantDashboard({
    super.key,
    required this.token,
    required this.userName,
  });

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
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // HEADER CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.orange, Color(0xFFFFB74D)],
                ),

                borderRadius: BorderRadius.circular(25),
              ),

              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,

                    child: Icon(Icons.person, color: Colors.orange, size: 35),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Text(
                          "Welcome Back",
                          style: TextStyle(color: Colors.white70),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Quick Actions",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ),

            const SizedBox(height: 15),

            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),

              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1,
              ),

              children: [
                DashboardCard(
                  title: "Transactions",
                  icon: Icons.swap_horiz,
                  color: Colors.blue,

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AssitantAgentAccounts(token: token),
                      ),
                    );
                  },
                ),

                DashboardCard(
                  title: "Expenses",
                  icon: Icons.receipt_long,
                  color: Colors.green,

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ExpenseMenuPage(token: token, role: "assistant"),
                      ),
                    );
                  },
                ),

                DashboardCard(
                  title: "Reports",
                  icon: Icons.analytics,
                  color: Colors.indigo,

                  onTap: () {
                    debugPrint("Reports clicked");
                  },
                ),

                DashboardCard(
                  title: "Profile",
                  icon: Icons.person_outline,
                  color: Colors.purple,

                  onTap: () {
                    debugPrint("Profile clicked");
                  },
                ),

                DashboardCard(
                  title: "Close Day",
                  icon: Icons.lock_clock,
                  color: Colors.red,

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CloseDayPage(
                          token: token,
                          userName: userName,
                          role: "assistant",
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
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
