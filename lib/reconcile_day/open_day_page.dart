import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../agent/agent_dashboard.dart';
import '../assistant/assistant_dashboard.dart';
import '../../API/config/api_config.dart';

class OpenDayPage extends StatefulWidget {
  final String token;
  final String userName;
  final String role;

  const OpenDayPage({super.key, required this.token, required this.userName,required this.role});

  @override
  State<OpenDayPage> createState() => _OpenDayPageState();
}

class _OpenDayPageState extends State<OpenDayPage> {
  final TextEditingController cashController = TextEditingController();
  bool isLoading = false;

  Future<void> openDay() async {
    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.amsApi}/open-day"),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer ${widget.token}",
        },
        body: jsonEncode({
          "opening_cash_balance": cashController.text.isEmpty
              ? 0
              : double.parse(cashController.text),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(data['message'])));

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

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A2F35),
      body: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "OPEN DAY",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Text("Welcome ${widget.userName}"),

              const SizedBox(height: 20),

              TextField(
                controller: cashController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Opening Cash Balance (Optional)",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: isLoading ? null : openDay,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("OPEN DAY"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
