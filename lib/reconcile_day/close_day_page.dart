import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../API/config/api_config.dart';
import '../agent/agent_dashboard.dart';
import '../assistant/assistant_dashboard.dart';

class CloseDayPage extends StatefulWidget {
  final String token;
  final String userName;
  final String role;

  const CloseDayPage({
    super.key,
    required this.token,
    required this.userName,
    required this.role,
  });

  @override
  State<CloseDayPage> createState() => _CloseDayPageState();
}

class _CloseDayPageState extends State<CloseDayPage> {
  final TextEditingController cashController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();

  bool isLoading = false;

  // Show discrepancy reason after backend detects difference
  bool showReasonOnly = false;

  Future<void> closeDay() async {
    // Validate closing cash
    if (cashController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter Closing Cash Balance")),
      );
      return;
    }

    final cash = double.tryParse(cashController.text);

    if (cash == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter valid amount")));
      return;
    }

    // Validate discrepancy reason
    if (showReasonOnly && reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Provide discrepancy reason")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.amsApi}/close-day"),

        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },

        body: jsonEncode({
          "closing_cash_balance": cash,

          "discrepancy_reason": reasonController.text.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      // Difference found
      if (response.statusCode == 200 && data["discrepancy"] == true) {
        setState(() {
          showReasonOnly = true;
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.orange,
            content: Text(
              "Cash difference detected. Please provide the reason.",
            ),
          ),
        );

        return;
      }

      // Success
      if (response.statusCode == 200) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(data["message"] ?? "Day closed successfully"),
          ),
        );

        if (widget.role == "agent") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AgentDashboard(
                token: widget.token,
                userName: widget.userName,
              ),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AssistantDashboard(
                token: widget.token,
                userName: widget.userName,
              ),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(data["message"] ?? "Failed")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A2F35),

      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 450,
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                // Page icon
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Color(0x140A2F35),
                  child: Icon(
                    Icons.lock_clock,
                    color: Color(0xFF0A2F35),
                    size: 42,
                  ),
                ),

                const SizedBox(height: 20),

                // Title
                const Text(
                  "CLOSE BUSINESS DAY",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 6),

                Text(
                  widget.userName,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 15),
                ),

                const SizedBox(height: 30),

                // Closing cash
                TextField(
                  controller: cashController,
                  readOnly: showReasonOnly,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  decoration: InputDecoration(
                    labelText: "Closing Cash Balance",

                    prefixIcon: const Icon(Icons.payments),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),

                    filled: showReasonOnly,
                    fillColor: Colors.grey.shade100,
                  ),
                ),

                const SizedBox(height: 20),

                // Warning message
                if (showReasonOnly)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),

                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,

                      borderRadius: BorderRadius.circular(12),

                      border: Border.all(color: Colors.orange),
                    ),

                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.orange),

                        SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            "A cash difference has been detected. Please provide the reason before completing the closing process.",
                            style: TextStyle(height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (showReasonOnly) const SizedBox(height: 20),

                // Reason
                if (showReasonOnly)
                  TextField(
                    controller: reasonController,
                    maxLines: 4,

                    decoration: InputDecoration(
                      labelText: "Discrepancy Reason",

                      prefixIcon: const Icon(Icons.edit_note),

                      alignLabelWithHint: true,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                const SizedBox(height: 30),

                // Button
                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton(
                    onPressed: isLoading ? null : closeDay,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : Text(
                            showReasonOnly ? "SUBMIT REASON" : "CLOSE DAY",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    cashController.dispose();
    reasonController.dispose();
    super.dispose();
  }
}
