import '../models/transaction_request.dart';
import '../models/transaction_history_model.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../API/config/api_config.dart';

class TransactionService {
  // network number format
  final Map<String, List<String>> networkPrefixes = {
    "VodaCom": ["074", "075", "076", "079"],

    "Airtel": ["068", "069", "078"],

    "Yas": ["065", "067", "071", "077"],

    "Halotel": ["062", "061"],

    "Ttcl": ["073"],
  };

  Future<Map<String, dynamic>> submitTransaction(
    TransactionRequest request,
  ) async {
    // print("submitTransaction called");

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

    // print("Phone validation passed");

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
      Uri.parse("${ApiConfig.simulationApi}/submit-transaction"),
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

    // return transaction details for success popup
    return data["data"];
  }

  // kwaajili ya kusave transaction history details kwenye database ya app
  Future<void> saveHistory(
    TransactionRequest request,
    Map<String, dynamic> response,
  ) async {
    await http.post(
      Uri.parse("${ApiConfig.amsApi}/save-transaction-history"),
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
      Uri.parse("${ApiConfig.simulationApi}/verify-customer"),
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

  // load all transactions for a specific network account
  Future<List<TransactionHistoryModel>> getNetworkTransactions({
    required String token,
    required int networkAccountId,
  }) async {
    final response = await http.get(
      Uri.parse(
        "${ApiConfig.amsApi}/network-transactions/$networkAccountId",
      ),
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data["message"] ?? "Failed to load transactions");
    }

    final List list = data["data"];

    return list.map((e) => TransactionHistoryModel.fromJson(e)).toList();
  }

  // load a single transaction details
  Future<TransactionHistoryModel> getTransactionDetails({
    required String token,
    required int transactionId,
  }) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.amsApi}/transaction-details/$transactionId"),
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data["message"] ?? "Transaction not found");
    }

    return TransactionHistoryModel.fromJson(data["data"]);
  }

  // reverse completed transaction
  Future<String> reverseTransaction({
    required String token,
    required String receiptNo,
  }) async {
    // first reverse on simulation database
    final simulationResponse = await http.post(
      Uri.parse("${ApiConfig.simulationApi}/reverse-transaction"),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"receipt_no": receiptNo}),
    );

    final simulationData = jsonDecode(simulationResponse.body);

    if (simulationResponse.statusCode != 200 ||
        simulationData["success"] != true) {
      throw Exception(simulationData["message"] ?? "Simulation reverse failed");
    }

    // after simulation success update local database
    final localResponse = await http.post(
      Uri.parse("${ApiConfig.amsApi}/reverse-transaction-history"),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({"receipt_no": receiptNo}),
    );

    final localData = jsonDecode(localResponse.body);

    if (localResponse.statusCode != 200 || localData["success"] != true) {
      throw Exception(localData["message"] ?? "Local reverse failed");
    }

    return localData["message"];
  }
}
