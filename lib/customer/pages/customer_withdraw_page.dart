import 'package:flutter/material.dart';

import '../services/customer_service.dart';

class CustomerWithdrawPage extends StatefulWidget {
  final Map customer;

  const CustomerWithdrawPage({super.key, required this.customer});

  @override
  State<CustomerWithdrawPage> createState() => _CustomerWithdrawPageState();
}

class _CustomerWithdrawPageState extends State<CustomerWithdrawPage> {
  final agentController = TextEditingController();

  final amountController = TextEditingController();

  bool loading = false;

  final service = CustomerService();

  Future<void> withdraw() async {
    if (agentController.text.trim().isEmpty) {
      showMessage("Enter agent code", Colors.red);

      return;
    }

    if (amountController.text.trim().isEmpty) {
      showMessage("Enter amount", Colors.red);

      return;
    }

    final confirm = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Confirm Withdrawal"),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text("Agent: ${agentController.text}"),

              const SizedBox(height: 10),

              Text("Amount: TZS ${amountController.text}"),
            ],
          ),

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

              child: const Text("Confirm"),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      // perform withdrawal
      final response = await service.customerWithdrawal(
        customerPhone: widget.customer['phone'],

        agentCode: agentController.text.trim(),

        amount: amountController.text.trim(),
      );

      // get latest customer balance
      final updatedCustomer = await service.getCustomerProfile(
        customerId: widget.customer['id'],
      );

      if (!mounted) {
        return;
      }

      showDialog(
        context: context,

        builder: (context) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),

                SizedBox(width: 10),

                Text("Success"),
              ],
            ),

            content: Text(
              "Withdrawal completed successfully\n\n"
              "Receipt: ${response['data']['receipt_no']}",
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);

                  // return updated customer to dashboard
                  Navigator.pop(context, updatedCustomer);
                },

                child: const Text("OK"),
              ),
            ],
          );
        },
      );

      agentController.clear();

      amountController.clear();
    } catch (e) {
      if (!mounted) {
        return;
      }

      showMessage(e.toString(), Colors.red);
    }

    setState(() {
      loading = false;
    });
  }

  void showMessage(String text, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: const Color(0xff0A2F35),

        foregroundColor: Colors.white,

        title: const Text("Withdraw Money"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Column(
          children: [
            walletCard(),

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(18),
              ),

              child: Column(
                children: [
                  TextField(
                    controller: agentController,

                    decoration: inputStyle("Agent Code", Icons.person_search),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: amountController,

                    keyboardType: TextInputType.number,

                    decoration: inputStyle("Amount", Icons.money),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,

                    height: 55,

                    child: ElevatedButton(
                      onPressed: loading ? null : withdraw,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff0A2F35),

                        foregroundColor: Colors.white,
                      ),

                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("WITHDRAW"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget walletCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff0A2F35), Color(0xff137177)],
        ),

        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            "Available Balance",

            style: TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 10),

          Text(
            "TZS ${widget.customer['mpesa_balance']}",

            style: const TextStyle(
              color: Colors.white,

              fontSize: 30,

              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,

      prefixIcon: Icon(icon),

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  @override
  void dispose() {
    agentController.dispose();

    amountController.dispose();

    super.dispose();
  }
}
