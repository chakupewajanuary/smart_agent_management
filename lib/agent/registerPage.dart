import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';

import '../screens/login_screen.dart';
import '../API/config/api_config.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controllers
  final fullnameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final locationController = TextEditingController();
  final businessnameController = TextEditingController();
  final nationalIDController = TextEditingController();
  final businessLicenseController = TextEditingController();
  final passwordController = TextEditingController();
  final tinNumberController = TextEditingController();

  // Errors
  String? fullnameError;
  String? usernameError;
  String? emailError;
  String? phoneError;
  String? locationError;
  String? businessnameError;
  String? nationalIDError;
  String? businessLicenseError;
  String? passwordError;
  String? tinNumberError;

  bool isLoading = false;
  bool hidePassword = true;

  Future<void> registerAgent() async {
    setState(() {
      fullnameError = null;
      usernameError = null;
      emailError = null;
      phoneError = null;
      locationError = null;
      businessnameError = null;
      nationalIDError = null;
      businessLicenseError = null;
      passwordError = null;
      tinNumberError = null;
    });

    bool hasError = false;

    // VALIDATION INSIDE FUNCTION
    if (fullnameController.text.trim().isEmpty) {
      fullnameError = "Full name is required";
      hasError = true;
    }

    if (usernameController.text.trim().isEmpty) {
      usernameError = "Username is required";
      hasError = true;
    }

    if (emailController.text.trim().isEmpty) {
      emailError = "Email is required";
      hasError = true;
    } else if (!emailController.text.contains('@')) {
      emailError = "Enter valid email";
      hasError = true;
    }

    if (phoneController.text.trim().isEmpty) {
      phoneError = "Phone is required";
      hasError = true;
    }

    if (locationController.text.trim().isEmpty) {
      locationError = "Location is required";
      hasError = true;
    }
    if (businessnameController.text.trim().isEmpty) {
      businessnameError = "Business name is required";
      hasError = true;
    }

    // national ID validation
    if (nationalIDController.text.trim().isEmpty) {
      nationalIDError = "National ID (NIDA) is required";
      hasError = true;
    } else {
      final nidaRegex = RegExp(r'^[0-9]{8}-[0-9]{5}-[0-9]{5}-[0-9]{2}$');

      if (!nidaRegex.hasMatch(nationalIDController.text.trim())) {
        nationalIDError =
            "Invalid NIDA format.\nExample: 19981234-12345-12345-12";
        hasError = true;
      }
    }
    // TIN number validation
    // TIN Number Validation
    if (tinNumberController.text.trim().isEmpty) {
      tinNumberError = "TIN Number is required";
      hasError = true;
    } else {
      final tinRegex = RegExp(r'^[0-9]{3}-[0-9]{3}-[0-9]{3}$');

      if (!tinRegex.hasMatch(tinNumberController.text.trim())) {
        tinNumberError = "Invalid TIN format.\nExample: 123-456-789";
        hasError = true;
      }
    }

    // business license validation

    // Business License Validation
    if (businessLicenseController.text.trim().isEmpty) {
      businessLicenseError = "Business License is required";
      hasError = true;
    } else {
      final businessLicenseRegex = RegExp(r'^BLA-[A-Z]{3}-\d{4}-\d{6}$');

      if (!businessLicenseRegex.hasMatch(
        businessLicenseController.text.trim(),
      )) {
        businessLicenseError =
            "Invalid Business License.\nExample: BLA-MOR-2026-000123";
        hasError = true;
      }
    }

    // Password Validation
    if (passwordController.text.isEmpty) {
      passwordError = "Password is required";
      hasError = true;
    } else {
      // At least 6 characters, uppercase, lowercase, number and special character
      final passwordRegex = RegExp(
        r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&^#()_+\-=\[\]{};:"\\|,.<>\/~`]).{6,}$',
      );

      if (!passwordRegex.hasMatch(passwordController.text)) {
        passwordError =
            "Use at least 6 characters including uppercase, lowercase, number and special character.\nExample: Janu@7899";
        hasError = true;
      }
    }

    setState(() {});
    if (hasError) return;

    setState(() => isLoading = true);

    try {
      // https://8168-197-186-8-89.ngrok-free.app 
      // http://127.0.0.1:8000/api/register-agent

      final response = await http.post(
        Uri.parse("${ApiConfig.amsApi}/register-agent"),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "fullname": fullnameController.text.trim(),
          "username": usernameController.text.trim(),
          "email": emailController.text.trim(),
          "phone": phoneController.text.trim(),
          "business_location": locationController.text.trim(),
          "business_name": businessnameController.text.trim(),
          "national_id": nationalIDController.text.trim(),
          "business_license": businessLicenseController.text.trim(),
          "tin_number": tinNumberController.text.trim(),
          "password": passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "Registered successfully"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      } else if (response.statusCode == 422) {
        final errors = data["errors"];

        setState(() {
          fullnameError = errors["fullname"]?.first;
          usernameError = errors["username"]?.first;
          emailError = errors["email"]?.first;
          phoneError = errors["phone"]?.first;
          locationError = errors["location"]?.first;
          businessnameError = errors["business_name"]?.first;
          nationalIDError = errors["national_id"]?.first;
          businessLicenseError = errors["business_license"]?.first;
          tinNumberError = errors["tin_number"]?.first;
          passwordError = errors["password"]?.first;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"] ?? "Registration failed"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Network error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget buildField(
    TextEditingController controller,
    String label,
    IconData icon,
    String? error,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          errorText: error,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF2563EB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.person_add_alt_1,
                      size: 60,
                      color: Colors.blue,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      "Agent Registration",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    buildField(
                      fullnameController,
                      "Full Name",
                      Icons.person,
                      fullnameError,
                    ),
                    buildField(
                      usernameController,
                      "Username",
                      Icons.account_circle,
                      usernameError,
                    ),
                    buildField(
                      emailController,
                      "Email",
                      Icons.email,
                      emailError,
                    ),
                    buildField(
                      phoneController,
                      "Phone",
                      Icons.phone,
                      phoneError,
                    ),
                    // location
                    buildField(
                      locationController,
                      "Location",
                      Icons.location_on,
                      locationError,
                    ),
                    // business name
                    buildField(
                      businessnameController,
                      "Business Name",
                      Icons.near_me_disabled,
                      businessnameError,
                    ),
                    const SizedBox(height: 16),

                    // nation id
                    TextField(
                      controller: nationalIDController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        NidaInputFormatter(),
                      ],
                      decoration: InputDecoration(
                        labelText: "National ID",
                        prefixIcon: Icon(Icons.badge),
                        errorText: nationalIDError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // business license
                    TextField(
                      controller: businessLicenseController,
                      keyboardType: TextInputType.text,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [BusinessLicenseInputFormatter()],
                      decoration: InputDecoration(
                        labelText: "Business License",
                        hintText: "BLA-MOR-2026-000123",
                        prefixIcon: const Icon(Icons.badge),
                        errorText: businessLicenseError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: tinNumberController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        TinInputFormatter(),
                      ],
                      decoration: InputDecoration(
                        labelText: "TIN Number",
                        prefixIcon: const Icon(Icons.numbers),
                        errorText: tinNumberError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // PASSWORD FIELD (special)
                    TextField(
                      controller: passwordController,
                      obscureText: hidePassword,
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: const Icon(Icons.lock),
                        errorText: passwordError,
                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: isLoading ? null : registerAgent,
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text("Create Account"),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already have an account?"),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => LoginPage()),
                            );
                          },
                          child: const Text("Login"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NidaInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll('-', '');

    if (text.length > 20) {
      text = text.substring(0, 20);
    }

    String formatted = '';

    for (int i = 0; i < text.length; i++) {
      formatted += text[i];

      if (i == 7 || i == 12 || i == 17) {
        if (i != text.length - 1) {
          formatted += '-';
        }
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class TinInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll('-', '');

    if (text.length > 9) {
      text = text.substring(0, 9);
    }

    String formatted = '';

    for (int i = 0; i < text.length; i++) {
      formatted += text[i];

      if ((i == 2 || i == 5) && i != text.length - 1) {
        formatted += '-';
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class BusinessLicenseInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.toUpperCase().replaceAll('-', '');

    // Maximum characters: BLA + MOR + 2026 + 000123 = 16
    if (text.length > 16) {
      text = text.substring(0, 16);
    }

    String formatted = "";

    for (int i = 0; i < text.length; i++) {
      formatted += text[i];

      if ((i == 2 || i == 5 || i == 9) && i != text.length - 1) {
        formatted += "-";
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
