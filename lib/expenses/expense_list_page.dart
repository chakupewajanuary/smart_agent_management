import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../services/expense_service.dart';

class ExpenseListPage extends StatefulWidget {
  final String token;

  const ExpenseListPage({
    super.key,
    required this.token,
  });

  @override
  State<ExpenseListPage> createState() => _ExpenseListPageState();
}

class _ExpenseListPageState extends State<ExpenseListPage> {

  final ExpenseService expenseService = ExpenseService();

  late Future<List<ExpenseModel>> expensesFuture;

  @override
  void initState() {
    super.initState();

    expensesFuture =
        expenseService.getExpenses(widget.token);
  }

  Future<void> refreshExpenses() async {
    setState(() {
      expensesFuture =
          expenseService.getExpenses(widget.token);
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2F35),
        title: const Text(
          "Expense List",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: refreshExpenses,

        child: FutureBuilder<List<ExpenseModel>>(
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
                child: Text(
                  snapshot.error.toString(),
                ),
              );
            }

            if (!snapshot.hasData ||
                snapshot.data!.isEmpty) {

              return const Center(
                child: Text(
                  "No expenses found",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }

            final expenses = snapshot.data!;

            return ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: expenses.length,

              itemBuilder: (context, index) {

                final expense = expenses[index];

                return Card(
                  elevation: 4,

                  margin: const EdgeInsets.only(
                    bottom: 12,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(15),
                  ),

                  child: Padding(
                    padding:
                        const EdgeInsets.all(15),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        Row(
                          children: [

                            const CircleAvatar(
                              backgroundColor:
                                  Colors.red,
                              child: Icon(
                                Icons.money_off,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                expense.expenseType,
                                style:
                                    const TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),
                            
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          "Amount: TZS ${expense.amount}",
                          style:
                              const TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          expense.description ??
                              "No description",
                        ),

                         const SizedBox(height: 8),

                        Text(
                          expense.status ??
                              "No status",
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}