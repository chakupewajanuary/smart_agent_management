import 'dart:convert';

import 'package:http/http.dart' as http;

class CustomerService {
  final String simulationUrl = "http://127.0.0.1:8001/api";

  final String localUrl = "http://127.0.0.1:8000/api";

  // customer withdrawal

  Future<Map<String, dynamic>> customerWithdrawal({
    required String customerPhone,

    required String agentCode,

    required String amount,
  }) async {
    try {
      // ==========================
      // STEP 1
      // SEND TO SIMULATION
      // ==========================

      final response = await http.post(
        Uri.parse("$simulationUrl/customer-withdrawal"),

        headers: {
          "Accept": "application/json",

          "Content-Type": "application/json",
        },

        body: jsonEncode({
          "customer_phone": customerPhone,

          "agent_code": agentCode,

          "transaction_type": "withdrawal",

          "transaction_amount": amount,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode != 200) {
        throw Exception(data['message'] ?? "Withdrawal failed");
      }

      // ==========================
      // STEP 2
      // SAVE LOCAL HISTORY
      // ONLY AFTER SUCCESS
      // ==========================

      await saveLocalTransaction(simulationResponse: data);

      return data;
    } catch (e) {
      throw Exception(e.toString().replaceAll("Exception:", ""));
    }
  }

  // ===================================
  // SAVE TRANSACTION TO LOCAL SYSTEM
  // ===================================

  Future<void> saveLocalTransaction({required Map simulationResponse}) async {
    final transaction = simulationResponse['data'];

    final response = await http.post(
      Uri.parse("$localUrl/save-customer-withdrawal-history"),

      headers: {
        "Accept": "application/json",

        "Content-Type": "application/json",
      },

      body: jsonEncode({
        "receipt_no": transaction['receipt_no'],

        "transaction_type": "withdraw",

        "amount": transaction['amount'],

        "commission": transaction['commission'],

        "customer_phone": transaction['customer_phone'],

        "customer_name": transaction['customer_name'],

        "agent_code": transaction['agent_code'],
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['message'] ?? "Saving local history failed");
    }
  }

  // ===================================
  // CUSTOMER TRANSACTION HISTORY
  // FROM SIMULATION
  // ===================================

  Future<List<dynamic>> getCustomerTransactions({
    required int customerId,
  }) async {
    final response = await http.get(
      Uri.parse("$simulationUrl/customer-transactions/$customerId"),

      headers: {"Accept": "application/json"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['message'] ?? "Failed loading transactions");
    }

    return data['data'];
  }

  // ===================================
  // REFRESH CUSTOMER PROFILE
  // ===================================

  Future<Map<String, dynamic>> getCustomerProfile({
    required int customerId,
  }) async {
    final response = await http.get(
      Uri.parse("$localUrl/customer-profile/$customerId"),

      headers: {"Accept": "application/json"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['message'] ?? "Failed loading customer");
    }

    return data['data'];
  }
}
