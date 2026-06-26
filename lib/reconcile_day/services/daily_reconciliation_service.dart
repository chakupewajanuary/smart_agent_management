import 'dart:convert';
import 'package:http/http.dart' as http;

class DailyReconciliationService {

  Future<String> openDay(
      String token,
      double openingCash,
      ) async {

    final response = await http.post(
      Uri.parse(
        "http://127.0.0.1:8000/api/open-day",
      ),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "opening_cash_balance": openingCash,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data["message"]);
    }

    return data["message"];
  }

  Future<String> closeDay(
      String token,
      double closingCash,
      String? reason,
      ) async {

    final response = await http.post(
      Uri.parse(
        "http://127.0.0.1:8000/api/close-day",
      ),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "closing_cash_balance": closingCash,
        "discrepancy_reason": reason,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data["message"]);
    }

    return data["message"];
  }
}