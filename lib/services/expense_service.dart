import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/expense_model.dart';

class ExpenseService {

  Future<String> addExpense(
      ExpenseModel expense,
      String token,
      ) async {

    final response = await http.post(
      Uri.parse(
        "http://127.0.0.1:8000/api/add-expense",
      ),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(expense.toJson()),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['message']);
    }

    return data['message'];
  }

  Future<List<ExpenseModel>> getExpenses(String token,) async {

    final response = await http.get(
      Uri.parse(
        "http://127.0.0.1:8000/api/get-expenses",
      ),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['message']);
    }

    return (data['data'] as List)
        .map((e) => ExpenseModel.fromJson(e))
        .toList();
  }

  Future<String> approveExpense(
      int expenseId,
      String token,
      ) async {

    final response = await http.post(
      Uri.parse(
        "http://127.0.0.1:8000/api/approve-expense/$expenseId",
      ),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['message']);
    }

    return data['message'];
  }

  Future<String> rejectExpense(
      int expenseId,
      String token,
      ) async {

    final response = await http.post(
      Uri.parse(
        "http://127.0.0.1:8000/api/reject-expense/$expenseId",
      ),
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(data['message']);
    }

    return data['message'];
  }
}