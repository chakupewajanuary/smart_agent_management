import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../transaction/transation_menu_page.dart';
import '../../transaction/network_transaction_history_page.dart';
import '../../../API/config/api_config.dart';

class AssitantAgentAccounts extends StatefulWidget {
  final String token;
  const AssitantAgentAccounts({super.key, required this.token});

  @override
  State<AssitantAgentAccounts> createState() => _AssitantAgentAccountsState();
}

class _AssitantAgentAccountsState extends State<AssitantAgentAccounts> {
  List networkAgentAccounts = [];
  bool isLoading = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Agent Accounts"),
        backgroundColor: const Color(0xFF0A2F35),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : networkAgentAccounts.isEmpty
          ? const Center(child: Text("No Accounts Found"))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: networkAgentAccounts.length,
              itemBuilder: (context, index) {
                final account = networkAgentAccounts[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // TOP HEADER
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(25),
                            topRight: Radius.circular(25),
                          ),
                          gradient: LinearGradient(
                            colors: [Color(0xFF012B33), Color(0xFF014D5A)],
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 35,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.account_balance_wallet,
                                size: 40,
                                color: Colors.orange,
                              ),
                            ),

                            const SizedBox(width: 20),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    account["network_account_name"] ?? "",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 26,
                                    ),
                                  ),

                                  Text(
                                    account["service_brand"] ?? "",
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 18,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            // FLOAT CARD
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7EFE8),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "AVAILABLE FLOAT",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  Text(
                                    "TZS ${account['current_float_balance']}",
                                    style: const TextStyle(
                                      color: Colors.orange,
                                      fontSize: 35,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 15),

                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Column(
                                      children: [
                                        const Icon(
                                          Icons.badge,
                                          color: Colors.teal,
                                        ),

                                        const SizedBox(height: 8),

                                        const Text("Agent Code"),

                                        Text(
                                          account["agent_code"] ?? "",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Column(
                                      children: [
                                        const Icon(
                                          Icons.phone,
                                          color: Colors.teal,
                                        ),

                                        const SizedBox(height: 8),

                                        const Text("Phone"),

                                        Text(
                                          account["registered_phone"] ?? "",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TransactionMenuPage(
                                        token: widget.token,
                                        account: account,
                                      ),
                                    ),
                                  );

                                  if (result == true) {
                                    getNetworkAgentAccounts();
                                  }
                                },
                                icon: const Icon(
                                  Icons.send,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  "TRANSACT NOW",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.receipt_long),
                                label: const Text("History"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xff0A2F35),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          NetworkTransactionHistoryPage(
                                            token: widget.token,
                                            networkAccountId: account["id"],
                                            networkName: account["network_name"],
                                          ),
                                    ),
                                  );

                                  if (result == true) {
                                    // refresh if needed
                                    getNetworkAgentAccounts();
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // widget for card above for agents account details

  Widget infoRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[700]),
        const SizedBox(width: 8),

        Text("$title: ", style: const TextStyle(fontWeight: FontWeight.bold)),

        Expanded(child: Text(value)),
      ],
    );
  }

  Future<void> getNetworkAgentAccounts() async {
    try {
      final response = await http.get(
        // Uri.parse("http://127.0.0.1:8000/api/get-agentsAssistant-accounts"),
         Uri.parse("${ApiConfig.amsApi}/get-agentsAssistant-accounts"),

        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          networkAgentAccounts.clear();
          networkAgentAccounts = data["data"];
          isLoading = false;
        });
      }
    } catch (e) {
      showMessage(e.toString());
      setState(() {
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void initState() {
    super.initState();
    getNetworkAgentAccounts();
  }
}
