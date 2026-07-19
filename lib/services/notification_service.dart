import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/notification_model.dart';
// import '../services/notification_service.dart';
// import '../services/notification_service.dart';
import '../API/config/api_config.dart';

class NotificationService {
  final String baseUrl = "${ApiConfig.amsApi}";

  Future<List<NotificationModel>> getNotifications({
    required String token,
  }) async {
    final response = await http.get(
      Uri.parse("$baseUrl/notifications"),

      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return (body["data"] as List)
          .map((e) => NotificationModel.fromJson(e))
          .toList();
    }

    throw Exception(body["message"]);
  }

  Future<void> markAsRead({required String token, required int id}) async {
    await http.post(
      Uri.parse("$baseUrl/notifications/$id/read"),

      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );
  }

  Future<void> markAllRead({required String token}) async {
    await http.post(
      Uri.parse("$baseUrl/notifications/read-all"),

      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );
  }
}
