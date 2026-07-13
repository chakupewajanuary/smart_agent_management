import 'package:flutter/material.dart';
import '../models/transaction_history_model.dart';
import '../services/transaction_service.dart';

class NetworkTransactionHistoryPage extends StatefulWidget {
  final String token;
  final int networkAccountId;
  final String networkName;

  const NetworkTransactionHistoryPage({
    super.key,
    required this.token,
    required this.networkAccountId,
    required this.networkName,
  });

  @override
  State<NetworkTransactionHistoryPage> createState() =>
      _NetworkTransactionHistoryPageState();
}

class _NetworkTransactionHistoryPageState
    extends State<NetworkTransactionHistoryPage> {
  final TransactionService service = TransactionService();

  List<TransactionHistoryModel> transactions = [];
  List<TransactionHistoryModel> filtered = [];

  bool loading = false;

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchTransactions();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // load transactions
  Future<void> fetchTransactions() async {
    setState(() => loading = true);

    try {
      final data = await service.getNetworkTransactions(
        token: widget.token,
        networkAccountId: widget.networkAccountId,
      );

      setState(() {
        transactions = data;
        filtered = data;
      });
    } catch (e) {
      showMessage(e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  // search
  void filterSearch(String value) {
    setState(() {
      filtered = transactions
          .where(
            (t) =>
                t.customerName.toLowerCase().contains(value.toLowerCase()) ||
                t.customerPhone.contains(value) ||
                t.transactionReference.contains(value),
          )
          .toList();
    });
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2F35),
        title: Text("${widget.networkName} Transactions"),
        actions: [
          IconButton(
            onPressed: fetchTransactions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: Column(
        children: [
          // SUMMARY
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Total Transactions: ${transactions.length}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  "Network: ${widget.networkName}",
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          // SEARCH
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              onChanged: filterSearch,
              decoration: InputDecoration(
                hintText: "Search by name, phone or reference",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // BODY
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                ? const Center(child: Text("No transactions found"))
                : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final t = filtered[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListTile(
                                contentPadding: EdgeInsets.zero,

                                onTap: () {
                                  showTransactionDialog(t);
                                },

                                leading: CircleAvatar(
                                  backgroundColor: Colors.orange,
                                  child: Text(
                                    t.transactionType.substring(0, 1),
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),

                                title: Text(t.customerName),

                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(t.customerPhone),
                                    Text("Ref: ${t.transactionReference}"),
                                    Text("Amount: ${t.amount}"),
                                  ],
                                ),

                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      t.transactionStatus,
                                      style: TextStyle(
                                        color: t.isSuccess
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    Text("TZS ${t.commission}"),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 10),

                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.visibility),
                                  label: const Text("View Details"),
                                  onPressed: () {
                                    showTransactionDialog(t);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // show transaction details
  void showTransactionDialog(TransactionHistoryModel transaction) {
    // print("==============================");
    print(transaction.transactionStatus);
    print(transaction.isSuccess);
    // print("==============================");
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Transaction Details"),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text("Reference : ${transaction.transactionReference}"),

                Text("Customer : ${transaction.customerName}"),

                Text("Phone : ${transaction.customerPhone}"),

                Text("Type : ${transaction.transactionType}"),

                Text("Amount : ${transaction.amount}"),

                Text("Commission : ${transaction.commission}"),

                Text("VAT : ${transaction.vat}"),

                Text("Status : ${transaction.transactionStatus}"),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text("Close"),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),

              onPressed: () async {
                Navigator.pop(context);

                try {
                  await service.reverseTransaction(
                    token: widget.token,

                    receiptNo: transaction.transactionReference,
                  );

                  showMessage("Transaction reversed successfully");

                  fetchTransactions();
                } catch (e) {
                  showMessage(e.toString());
                }
              },

              child: const Text("Reverse Transaction"),
            ),
          ],
        );
      },
    );
  }
}
