import '../models/transaction_request.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;

class TransactionService {
  // network number format
  final Map<String, List<String>> networkPrefixes = {
    "VodaCom": ["074", "075", "076", "079"],

    "Airtel": ["068", "069", "078"],

    "Yas": ["065", "067", "071", "077"],

    "Halotel": ["062", "061"],

    "Ttcl": ["073"],
  };

  Future<void> submitTransaction(TransactionRequest request) async {
    print("submitTransaction called");

    if (request.customerPhone.isEmpty) {
      throw Exception("Phone number is required");
    }
    if (request.customerPhone.length != 10) {
      throw Exception("Phone number is 10 digit eg, 0742986210");
    }

    // network customer phonenumber
    final prefixes = networkPrefixes[request.networkName];

    if (prefixes == null) {
      throw Exception("Unknown network");
    }

    final isValid = prefixes.any(
      (prefix) => request.customerPhone.startsWith(prefix),
    );

    if (!isValid) {
      throw Exception(
        "Customer number does not belong to ${request.networkName}",
      );
    }

    print("Phone validation passed");

    if (request.serviceType.isEmpty) {
      throw Exception("Select service type");
    }

    if (request.amount.isEmpty) {
      throw Exception("Amount is required");
    }

    String transactionType = request.serviceType;

    if (request.serviceType == "bill") {
      transactionType = request.billType ?? "";
    }

    // communicate to database
    final response = await http.post(
      Uri.parse("http://127.0.0.1:8001/api/submit-transaction"),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer ${request.token}",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        // "agent_id": request.networkAccountId,
        "agent_code": request.agentCode,
        "customer_phone": request.customerPhone,
        "transaction_type": transactionType,
        "transaction_amount": request.amount,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data["message"]);
    }

    await saveHistory(request, data);
  }

  // kwaajili ya kusave transaction history details kwenye database ya app
  Future<void> saveHistory(
    TransactionRequest request,
    Map<String, dynamic> response,
  ) async {
    await http.post(
      Uri.parse("http://127.0.0.1:8000/api/save-transaction-history"),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer ${request.token}",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "network_account_id": request.networkAccountId,

        "customer_phone": request.customerPhone,
        "customer_name": response["data"]["customer_name"],

        "transaction_type": request.serviceType,

        "amount": request.amount,

        "commission": response["data"]["commission"],

        "receipt_no": response["data"]["receipt_no"],

        "performed_by": request.agentCode,
      }),
    );
  }

  // for customer verification name
  Future<Map<String, dynamic>> verifyCustomer(String phoneNumber) async {
    final response = await http.post(
      Uri.parse("http://127.0.0.1:8001/api/verify-customer"),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"customer_phone": phoneNumber}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data["message"] ?? "Customer not found");
    }

    return data["data"];
  }
}
