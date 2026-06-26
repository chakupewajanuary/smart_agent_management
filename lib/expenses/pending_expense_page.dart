import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../services/expense_service.dart';

class PendingExpensePage extends StatefulWidget {
  final String token;

  const PendingExpensePage({
    super.key,
    required this.token,
  });

  @override
  State<PendingExpensePage> createState() => _PendingExpensePageState();
}

class _PendingExpensePageState extends State<PendingExpensePage> {
  final ExpenseService expenseService = ExpenseService();

  late Future<List<ExpenseModel>> expensesFuture;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() {
    expensesFuture = expenseService.getExpenses(widget.token);
  }

  Future<void> approveExpense(int expenseId) async {
    try {
      await expenseService.approveExpense(
        expenseId,
        widget.token,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Expense Approved"),
          backgroundColor: Colors.green,
        ),
      );

      setState(() {
        loadData();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> rejectExpense(int expenseId) async {
    try {
      await expenseService.rejectExpense(
        expenseId,
        widget.token,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Expense Rejected"),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        loadData();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2F35),
        title: const Text(
          "Pending Expenses",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: FutureBuilder<List<ExpenseModel>>(
        future: expensesFuture,
        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(snapshot.error.toString()),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text("No data found"),
            );
          }

          // SHOW ONLY PENDING EXPENSES
          final pendingExpenses = snapshot.data!
              .where((expense) => expense.status == "pending")
              .toList();

          if (pendingExpenses.isEmpty) {
            return const Center(
              child: Text(
                "No pending expenses",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: pendingExpenses.length,
            itemBuilder: (context, index) {

              final expense = pendingExpenses[index];

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(15),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(
                        expense.expenseType,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Amount: TZS ${expense.amount}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        expense.description ?? "No description",
                      ),

                      const SizedBox(height: 15),

                      Row(
                        children: [

                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.check),
                              label: const Text("Approve"),

                              style:
                                  ElevatedButton.styleFrom(
                                backgroundColor:
                                    Colors.green,
                              ),

                              onPressed: () {
                                if (expense.id != null) {
                                  approveExpense(
                                    expense.id!,
                                  );
                                }
                              },
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.close),
                              label: const Text("Reject"),

                              style:
                                  ElevatedButton.styleFrom(
                                backgroundColor:
                                    Colors.red,
                              ),

                              onPressed: () {
                                if (expense.id != null) {
                                  rejectExpense(
                                    expense.id!,
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}