import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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
  bool hasDiscrepancy = false;

  // baada ya amount kutumwa na difference kupatikana
  bool showReasonOnly = false;

  Future<void> closeDay() async {
    // STEP ONE: KUINGIZA CASH
    if (!showReasonOnly) {
      if (cashController.text.trim().isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Enter cash")));
        return;
      }

      final cash = double.tryParse(cashController.text);

      if (cash == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Enter valid amount")));
        return;
      }
    }

    // STEP TWO: REASON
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
        Uri.parse("http://127.0.0.1:8000/api/close-day"),

        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },

        body: jsonEncode({
          "closing_cash_balance": double.parse(cashController.text),

          "discrepancy_reason": reasonController.text.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (data['discrepancy'] == true) {
          setState(() {
            showReasonOnly = true;
            hasDiscrepancy = true;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Difference found. Provide reason"),

              backgroundColor: Colors.orange,
            ),
          );

          return;
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? "Day closed successfully"),

            backgroundColor: Colors.green,
          ),
        );

        // redirect dashboard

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
        ).showSnackBar(SnackBar(content: Text(data['message'] ?? "Failed")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A2F35),

      body: Center(
        child: Container(
          width: 450,

          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius: BorderRadius.circular(15),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(Icons.lock_clock, size: 60, color: Color(0xFF0A2F35)),

              const SizedBox(height: 10),

              const Text(
                "CLOSE BUSINESS DAY",

                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 5),

              Text(widget.userName, style: const TextStyle(color: Colors.grey)),

              const SizedBox(height: 20),

              // CASH INPUT
              if (!showReasonOnly)
                TextField(
                  controller: cashController,

                  keyboardType: TextInputType.number,

                  decoration: const InputDecoration(
                    labelText: "Closing Cash Balance",

                    border: OutlineInputBorder(),
                  ),
                ),

              const SizedBox(height: 15),

              // SWITCH ONLY FIRST STEP
              if (!showReasonOnly)
                SwitchListTile(
                  value: hasDiscrepancy,

                  activeColor: Colors.red,

                  title: const Text("Discrepancy Found?"),

                  onChanged: (value) {
                    setState(() {
                      hasDiscrepancy = value;
                    });
                  },
                ),

              // REASON FIELD
              if (hasDiscrepancy)
                Column(
                  children: [
                    const SizedBox(height: 10),

                    TextField(
                      controller: reasonController,

                      maxLines: 3,

                      decoration: const InputDecoration(
                        labelText: "Discrepancy Reason",

                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,

                height: 50,

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),

                  onPressed: isLoading ? null : closeDay,

                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "CLOSE DAY",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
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
