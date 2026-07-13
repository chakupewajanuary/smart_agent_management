import 'package:flutter/material.dart';

import '../models/transaction_request.dart';
import '../services/transaction_service.dart';
// import '../../transaction/network_transaction_history_page.dart';

class TransactionMenuPage extends StatefulWidget {
  final Map<String, dynamic> account;
  final String token;

  const TransactionMenuPage({
    super.key,
    required this.account,
    required this.token,
  });

  @override
  State<TransactionMenuPage> createState() => _TransactionMenuPageState();
}

class _TransactionMenuPageState extends State<TransactionMenuPage> {
  final phoneController = TextEditingController();
  final amountController = TextEditingController();
  final descriptionController = TextEditingController();

  String? selectedService;
  String? selectedBillType;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6F9),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2F35),
        foregroundColor: Colors.white,
        title: const Text("Mobile Money Transaction"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ACCOUNT CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF012B33), Color(0xFF014D5A)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.account['network_account_name'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    widget.account['network_name'] ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "AVAILABLE FLOAT",
                    style: TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "TZS ${widget.account['current_float_balance']}",
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // PHONE
            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: "Customer Phone Number",
                prefixIcon: const Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // SERVICE
            DropdownButtonFormField<String>(
              value: selectedService,
              decoration: InputDecoration(
                labelText: "Service Type",
                prefixIcon: const Icon(Icons.miscellaneous_services),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: "deposit",
                  child: Text("Deposit To Customer"),
                ),

                DropdownMenuItem(value: "bill", child: Text("Bill Payment")),
              ],
              onChanged: (value) {
                setState(() {
                  selectedService = value;
                });
              },
            ),

            const SizedBox(height: 15),

            // BILL TYPE
            if (selectedService == "bill")
              Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedBillType,
                    decoration: InputDecoration(
                      labelText: "Bill Type",
                      prefixIcon: const Icon(Icons.receipt),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "minutes",
                        child: Text("Minutes"),
                      ),
                      DropdownMenuItem(
                        value: "bundle",
                        child: Text("Bundle (MB)"),
                      ),
                      DropdownMenuItem(
                        value: "both",
                        child: Text("Minutes + Bundle"),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedBillType = value;
                      });
                    },
                  ),

                  const SizedBox(height: 15),
                ],
              ),

            // AMOUNT
            TextFormField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Amount",
                prefixIcon: const Icon(Icons.money),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.send),
                label: isLoading
                    ? const SizedBox(
                        height: 25,
                        width: 25,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : Text(
                        "PERFORM TRANSACTION",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: isLoading
                    ? null
                    : () async {
                        // phone validation
                        if (phoneController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Enter customer phone number"),
                            ),
                          );
                          return;
                        }

                        // amount validation
                        if (amountController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Enter amount")),
                          );
                          return;
                        }

                        // service validation
                        if (selectedService == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Select service type"),
                            ),
                          );
                          return;
                        }

                        // bill validation
                        if (selectedService == "bill" &&
                            selectedBillType == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Select bill type")),
                          );
                          return;
                        }

                        try {
                          final prefixes = TransactionService()
                              .networkPrefixes[widget.account["network_name"]];

                          if (prefixes == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Unknown network")),
                            );
                            return;
                          }

                          final isValidNetwork = prefixes.any(
                            (prefix) =>
                                phoneController.text.trim().startsWith(prefix),
                          );

                          if (!isValidNetwork) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Customer number does not belong to ${widget.account["network_name"]}",
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          // verify customer first
                          final customer = await TransactionService()
                              .verifyCustomer(phoneController.text.trim());

                          if (!mounted) return;

                          final bool? confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),

                                title: const Row(
                                  children: [
                                    Icon(
                                      Icons.verified_user_rounded,
                                      color: Colors.green,
                                      size: 30,
                                    ),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        "Verify Customer Details",
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                content: SingleChildScrollView(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // message to agent
                                      const Text(
                                        "Hello!, Agent or Assistant, before you proceed with this transaction, please carefully verify that the customer details below are correct. Once the transaction has been confirmed and processed, it may not be possible to reverse it immediately need to wait until network operator service provider to authorize.",
                                        style: TextStyle(
                                          fontSize: 15,
                                          height: 1.5,
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: const Color(0xffF5F7FA),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: Colors.green.shade300,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.person,
                                                  color: Colors.green,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    "Customer Name : ${customer["customer_name"]}",
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const Divider(height: 25),

                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.phone_android,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    customer["customer_phone"],
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(height: 12),

                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.miscellaneous_services,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    selectedService == "deposit"
                                                        ? "Deposit"
                                                        : selectedBillType ==
                                                              "minutes"
                                                        ? "Buy Airtime"
                                                        : selectedBillType ==
                                                              "bundle"
                                                        ? "Buy Internet Bundle"
                                                        : "Buy Airtime + Bundle",
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(height: 12),

                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.account_balance_wallet,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    "TZS ${amountController.text}",
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.green,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade50,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: Colors.orange,
                                          ),
                                        ),
                                        child: const Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.warning_amber_rounded,
                                              color: Colors.orange,
                                            ),
                                            SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                "Please ensure the customer's name, phone number, selected service and transaction amount are correct before continuing. Press CONFIRM only if all details have been verified.",
                                                style: TextStyle(height: 1.5),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                actions: [
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    icon: const Icon(Icons.close),
                                    label: const Text("Cancel"),
                                  ),

                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 12,
                                      ),
                                    ),
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    icon: const Icon(Icons.check_circle),
                                    label: const Text("Confirm & Continue"),
                                  ),
                                ],
                              );
                            },
                          );

                          // cancelled
                          if (confirmed != true) {
                            return;
                          }

                          // create request
                          final request = TransactionRequest(
                            networkAccountId: widget.account["id"],

                            agentCode: widget.account["agent_code"],

                            networkName: widget.account["network_name"],

                            customerPhone: phoneController.text.trim(),

                            serviceType: selectedService!,

                            billType: selectedBillType,

                            amount: amountController.text.trim(),

                            token: widget.token,
                          );
                          // start loading before API call
                          setState(() {
                            isLoading = true;
                          });

                          // submit transaction
                          final transactionResponse = await TransactionService()
                              .submitTransaction(request);
                          // stop loading after success
                          if (mounted) {
                            setState(() {
                              isLoading = false;
                            });
                          }

                          if (!mounted) return;

                          // show professional success popup after transaction completion
                          await showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) {
                              return AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),

                                title: const Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                      size: 35,
                                    ),

                                    SizedBox(width: 10),

                                    Text(
                                      "Success",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),

                                content: Column(
                                  mainAxisSize: MainAxisSize.min,

                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    const Text(
                                      "Transaction completed successfully",
                                      style: TextStyle(fontSize: 16),
                                    ),

                                    const SizedBox(height: 20),

                                    Container(
                                      width: double.infinity,

                                      padding: const EdgeInsets.all(15),

                                      decoration: BoxDecoration(
                                        color: const Color(0xffF5F7FA),

                                        borderRadius: BorderRadius.circular(12),
                                      ),

                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,

                                        children: [
                                          Text(
                                            "Receipt No: ${transactionResponse['receipt_no']}",

                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),

                                          // const SizedBox(height: 8),
                                          Text(
                                            "Phone: ${customer["customer_phone"]}",
                                          ),

                                          const SizedBox(height: 8),

                                          Text(
                                            "Amount: TZS ${amountController.text}",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),

                                          const SizedBox(height: 8),

                                          Text("Service: ${selectedService}"),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 15),

                                    const Text(
                                      "Please keep your receipt number for future reference.",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),

                                actions: [
                                  SizedBox(
                                    width: double.infinity,

                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,

                                        foregroundColor: Colors.white,

                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),

                                      onPressed: () {
                                        Navigator.pop(context);

                                        Navigator.pop(context, true);
                                      },

                                      child: const Text(
                                        "OK",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );

                          Navigator.pop(context, true);
                        } catch (e) {
                          if (!mounted) return;
                          setState(() {
                            isLoading = false;
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.red,
                              content: Text(
                                e.toString().replaceAll("Exception: ", ""),
                              ),
                            ),
                          );
                        }
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
