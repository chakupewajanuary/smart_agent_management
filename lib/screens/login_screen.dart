import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// import your dashboards
import '../agent/agent_dashboard.dart';
import '../agent/registerPage.dart';
import '../assistant/assistant_dashboard.dart';
import '../customer/pages/customer_dashboard.dart';
import '../reconcile_day/close_day_page.dart';
import '../reconcile_day/open_day_page.dart' show OpenDayPage;
import '../API/config/api_config.dart'; // Import the ApiConfig class for API URLs

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  String? validUsername;
  String? validPassword;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isMobile = constraints.maxWidth < 700;

          if (isMobile) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  // TOP INFO SECTION
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(30),
                    color: const Color(0xFF0A2F35),
                    child: const Column(
                      children: [
                        Text(
                          "AGENT MANAGEMENT",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 20),

                        Text(
                          "Agent Management System (AMS) is a secure mobile application designed to manage and monitor mobile money agents and assistants efficiently.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  // LOGIN CARD
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: loginCard(),
                  ),
                ],
              ),
            );
          }

          return Row(
            children: [
              Expanded(
                flex: 6,
                child: Container(
                  padding: const EdgeInsets.all(40),
                  color: const Color(0xFF0A2F35),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "AGENT MANAGEMENT",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 25),

                        Text(
                          "Agent Management System (AMS) is a secure mobile application designed to manage and monitor mobile money agents and assistants efficiently.\n\n"
                          "The system provides a centralized platform for handling daily financial operations, ensuring accuracy, transparency, and accountability.\n\n"
                          "Key functionalities include:\n"
                          "• Agent and Assistant Management\n"
                          "• Customer Transactions Processing\n"
                          "• Cash and Float Tracking\n"
                          "• Commission Calculations\n"
                          "• Financial Reports and Insights\n\n"
                          "By logging into this application, users agree to comply with the terms and conditions of use. All activities are monitored for security and operational purposes in accordance with organizational policies.",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            height: 1.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Expanded(flex: 4, child: Center(child: loginCard())),
            ],
          );
        },
      ),
    );
  }

  Widget loginCard() {
    return Container(
      width: 380,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // login fields zako zote hapa
          TextField(
            controller: usernameController,
            decoration: InputDecoration(
              labelText: "Username",
              prefixIcon: const Icon(Icons.person),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              errorText: validUsername,
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: "Password",
              prefixIcon: const Icon(Icons.lock),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              errorText: validPassword,
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: isLoading ? null : login,
              child: isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text("Login"),
            ),
          ),

          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              // Navigate to the password recovery page
            },
            child: const Text("Forgot Password?"),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              // Navigate to the registration page
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => RegisterPage()),
              );
            },
            child: const Text("Don't have an account? Register"),
          ),
        ],
      ),
    );
  }

  Future<void> login() async {
    setState(() {
      validUsername = null;
      validPassword = null;
    });

    String username = usernameController.text.trim();
    String password = passwordController.text.trim();

    if (username.isEmpty) {
      setState(() => validUsername = "Username required");
      return;
    }

    if (password.isEmpty) {
      setState(() => validPassword = "Password required");
      return;
    }
    setState(() => isLoading = true);

    try {
      // ============================
      // CUSTOMER LOGIN (SIMULATION)
      // ============================

      final customerResponse = await http
          .post(
            Uri.parse("${ApiConfig.simulationApi}/customer/login"),

            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
              "ngrok-skip-browser-warning": "true",
            },

            body: jsonEncode({"phone": username, "password": password}),
          )
          .timeout(const Duration(seconds: 15));

      if (customerResponse.statusCode == 200) {
        final customerData = jsonDecode(customerResponse.body);

        usernameController.clear();
        passwordController.clear();

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                CustomerDashboard(customer: customerData['customer']),
          ),
        );

        return;
      }

      // AGENT / ASSISTANT LOGIN (AMS)

      final response = await http
          .post(
            Uri.parse("${ApiConfig.amsApi}/login"),

            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
              "ngrok-skip-browser-warning": "true",
            },

            body: jsonEncode({"username": username, "password": password}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        String nextStep = data['next_step'];
        String token = data['token'];
        Map user = data['user'];

        usernameController.clear();
        passwordController.clear();

        if (!mounted) return;

        // DAY STATUS CHECK

        if (nextStep == 'open_day') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => OpenDayPage(
                token: token,
                userName: user['username'],
                role: user['role'],
              ),
            ),
          );
        } else if (nextStep == 'close_day') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => CloseDayPage(
                token: token,
                userName: user['username'],
                role: user['role'],
              ),
            ),
          );
        } else {
          // ROLE REDIRECTION

          if (user['role'] == 'agent') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    AgentDashboard(token: token, userName: user['username']),
              ),
            );
          } else if (user['role'] == 'assistant') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => AssistantDashboard(
                  token: token,
                  userName: user['username'],
                ),
              ),
            );
          }
        }
      } else {
        final data = jsonDecode(response.body);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "Login failed"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Connection Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}
