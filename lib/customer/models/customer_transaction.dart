class CustomerTransaction {
  final int id;

  final String receiptNo;

  final String transactionType;

  final double amount;

  final double charges;

  final String status;

  final String agentCode;

  final String date;

  CustomerTransaction({
    required this.id,

    required this.receiptNo,

    required this.transactionType,

    required this.amount,

    required this.charges,

    required this.status,

    required this.agentCode,

    required this.date,
  });

  factory CustomerTransaction.fromJson(Map<String, dynamic> json) {
    return CustomerTransaction(
      id: json['id'],

      receiptNo: json['receipt_no'] ?? '',

      transactionType: json['tx_type'] ?? '',

      amount: double.parse(json['amount'].toString()),

      charges: double.parse(json['charges'].toString()),

      status: json['status'] ?? '',

      agentCode: json['agent_code'] ?? '',

      date: json['created_at'] ?? '',
    );
  }
}
