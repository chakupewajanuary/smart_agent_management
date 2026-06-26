import 'package:flutter/material.dart';

import 'add_expense_page.dart';
import 'expense_list_page.dart';
import 'pending_expense_page.dart';

class ExpenseMenuPage extends StatelessWidget {
  final String token;
  final String role;

  const ExpenseMenuPage({
    super.key,
    required this.token,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: role == "agent"
            ? const Color(0xFF0A2F35)
            : Colors.orange,
        title: const Text(
          "Expense Management",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: role == "agent"
                    ? const Color(0xFF0A2F35)
                    : Colors.orange,

                borderRadius: BorderRadius.circular(16),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    "Expense Center",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    role == "agent"
                        ? "Manage all business expenses"
                        : "Record and monitor expenses",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.2,

                children: [
                  DashboardCard(
                    title: "Add Expense",
                    subtitle: "Record new expense",
                    icon: Icons.add_circle,
                    color: Colors.green,

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AddExpensePage(token: token),
                        ),
                      );
                    },
                  ),

                  DashboardCard(
                    title: "View Expenses",
                    subtitle: "All expenses",
                    icon: Icons.receipt_long,
                    color: Colors.blue,

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ExpenseListPage(token: token),
                        ),
                      );
                    },
                  ),

                  if (role == "agent")
                    DashboardCard(
                      title: "Approve",
                      subtitle: "Pending requests",
                      icon: Icons.verified,
                      color: Colors.deepOrange,

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PendingExpensePage(token: token),
                          ),
                        );
                      },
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

class DashboardCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.all(15),

        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 40,
            ),

            const SizedBox(height: 12),

            Text(
              title,
              textAlign: TextAlign.center,

              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              subtitle,
              textAlign: TextAlign.center,

              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}