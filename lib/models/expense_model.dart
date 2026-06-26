class ExpenseModel {
  final int? id;
  final String expenseType;
  final String amount;
  final String? description;
  final String? status;

  ExpenseModel({
    this.id,
    required this.expenseType,
    required this.amount,
    this.description,
    this.status
  });

  Map<String, dynamic> toJson() {
    return {
      "expense_type": expenseType,
      "amount": amount,
      "description": description,
      
    };
  }

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'],
      expenseType: json['expense_type'],
      amount: json['amount'].toString(),
      description: json['description'],
      status: json['status'],
    );
  }
}