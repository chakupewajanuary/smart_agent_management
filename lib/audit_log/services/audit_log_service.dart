import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/audit_log_model.dart';
import '../../API/config/api_config.dart';

class AuditLogService {
  static const String baseUrl = "${ApiConfig.amsApi}";

  Future<List<AuditLogModel>> getAuditLogs(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/audit-logs"),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);

      final List logs = body["data"]["data"];

      return logs
          .map((e) => AuditLogModel.fromJson(e))
          .toList();
    }

    throw Exception("Failed to load audit logs");
  }

  Future<AuditLogModel> getAuditLog(
    String token,
    int id,
  ) async {
    final response = await http.get(
      Uri.parse("$baseUrl/audit-logs/$id"),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);

      return AuditLogModel.fromJson(body["data"]);
    }

    throw Exception("Unable to load audit log");
  }

  Future<bool> deleteAuditLog(
    String token,
    int id,
  ) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/audit-logs/$id"),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    return response.statusCode == 200;
  }

  Future<bool> clearAuditLogs(String token) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/audit-logs"),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    return response.statusCode == 200;
  }
}