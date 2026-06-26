import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../services/expense_service.dart';

class AddExpensePage extends StatefulWidget {
  final String token;

  const AddExpensePage({
    super.key,
    required this.token,
  });

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {

  final ExpenseService _expenseService = ExpenseService();

  final TextEditingController expenseTypeController =
      TextEditingController();

  final TextEditingController amountController =
      TextEditingController();

  final TextEditingController descriptionController =
      TextEditingController();

  bool isLoading = false;

  Future<void> saveExpense() async {

    if (expenseTypeController.text.isEmpty ||
        amountController.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Expense type and amount required"),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    try {

      setState(() {
        isLoading = true;
      });

      ExpenseModel expense = ExpenseModel(
        expenseType: expenseTypeController.text,
        amount: amountController.text,
        description: descriptionController.text,
      );

      String message = await _expenseService.addExpense(
        expense,
        widget.token,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
        ),
      );

      expenseTypeController.clear();
      amountController.clear();
      descriptionController.clear();

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );

    } finally {

      setState(() {
        isLoading = false;
      });
    }
  }

  Widget customField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2F35),
        title: const Text(
          "Add Expense",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: const Color(0xFF0A2F35),
                borderRadius: BorderRadius.circular(16),
              ),

              child: const Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(
                    "Expense Recording",
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Record business expenses",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Card(
              elevation: 3,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),

              child: Padding(
                padding: const EdgeInsets.all(18),

                child: Column(
                  children: [

                    customField(
                      controller:
                          expenseTypeController,
                      label: "Expense Type",
                      icon: Icons.category,
                    ),

                    customField(
                      controller:
                          amountController,
                      label: "Amount",
                      icon: Icons.money,
                    ),

                    customField(
                      controller:
                          descriptionController,
                      label: "Description",
                      icon: Icons.description,
                      maxLines: 4,
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      height: 55,

                      child: ElevatedButton.icon(
                        onPressed:
                            isLoading ? null : saveExpense,

                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.green,
                        ),

                        icon: const Icon(
                          Icons.save,
                          color: Colors.white,
                        ),

                        label: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Save Expense",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}