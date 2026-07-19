import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../API/config/api_config.dart';

class DailyReconciliationService {

  Future<String> openDay(
      String token,
      double openingCash,
      ) async {

    final response = await http.post(
      Uri.parse(
        "${ApiConfig.amsApi}/open-day",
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
        "${ApiConfig.amsApi}/close-day",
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