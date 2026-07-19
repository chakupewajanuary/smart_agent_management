import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/customer_service.dart';
import '../../API/config/api_config.dart';

class CustomerTransactionHistory extends StatefulWidget {
  final Map customer;

  const CustomerTransactionHistory({super.key, required this.customer});

  @override
  State<CustomerTransactionHistory> createState() =>
      _CustomerTransactionHistoryState();
}

class _CustomerTransactionHistoryState
    extends State<CustomerTransactionHistory> {
  List transactions = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();

    loadTransactions();
  }

  Future<void> loadTransactions() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.simulationApi}/customer/transactions"),

        headers: {
          "Content-Type": "application/json",

          "Accept": "application/json",
        },

        body: jsonEncode({"customer_id": widget.customer['id']}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          transactions = data['transactions'];
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: const Color(0xff0A2F35),

        title: const Text("My Transactions"),
      ),

      body: RefreshIndicator(
        onRefresh: loadTransactions,

        child: loading
            ? const Center(child: CircularProgressIndicator())
            : transactions.isEmpty
            ? const Center(
                child: Text(
                  "No transactions found",

                  style: TextStyle(fontSize: 18),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(15),

                itemCount: transactions.length,

                itemBuilder: (context, index) {
                  final tx = transactions[index];

                  return transactionCard(tx);
                },
              ),
      ),
    );
  }

  Widget transactionCard(Map tx) {
    bool success = tx['status'] == "completed";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),

        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Text(
                tx['tx_type'],

                style: const TextStyle(
                  fontSize: 18,

                  fontWeight: FontWeight.bold,
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,

                  vertical: 5,
                ),

                decoration: BoxDecoration(
                  color: success ? Colors.green : Colors.grey,

                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  tx['status'],

                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          detail("Receipt", tx['receipt_no']),

          detail("Amount", "TZS ${tx['amount']}"),

          detail("Charges", "TZS ${tx['charges']}"),

          detail(
            "Agent",

            tx['agent'] != null ? tx['agent']['agent_code'] : "N/A",
          ),

          detail("Date", tx['created_at']),
        ],
      ),
    );
  }

  Widget detail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [
          Text(title, style: const TextStyle(color: Colors.grey)),

          Flexible(
            child: Text(
              value,

              textAlign: TextAlign.right,

              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
