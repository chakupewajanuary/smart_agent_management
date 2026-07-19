import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/agent_dashboard_model.dart';
import '../models/assistant_dashboard_model.dart';
import '../models/admin_dashboard_model.dart';
import '../../API/config/api_config.dart';

class DashboardService {
  static const String baseUrl = "${ApiConfig.amsApi}";

  // agent dashboard
  Future<DashboardModel> getDashboardSummary(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/dashboard/summary"),
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    // print("STATUS CODE: ${response.statusCode}");
    // print("BODY: ${response.body}");

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return DashboardModel.fromJson(json);
    }

    throw Exception("Failed to load dashboard summary");
  }

  // Assistant Dashboard
  Future<AssistantDashboardModel> getAssistantDashboard(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/dashboard/summary"),
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return AssistantDashboardModel.fromJson(jsonDecode(response.body));
    }

    throw Exception("Failed to load Assistant Dashboard");
  }

  // Admin Dashboard
  
  Future<AdminDashboardModel> getAdminDashboard(String token) async {
  final response = await http.get(
    Uri.parse("$baseUrl/dashboard/summary"),
    headers: {
      "Accept": "application/json",
      "Authorization": "Bearer $token",
    },
  );

  if (response.statusCode == 200) {
    return AdminDashboardModel.fromJson(jsonDecode(response.body));
  }

  throw Exception("Failed to load Admin Dashboard");
}
}
