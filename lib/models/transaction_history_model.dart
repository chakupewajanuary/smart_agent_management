class TransactionHistoryModel {
  final int id;

  final String transactionReference;

  final String transactionType;

  final double amount;

  final double commission;

  final double vat;

  final String customerName;

  final String customerPhone;

  final int networkAccountId;

  final int performedBy;

  final String transactionStatus;

  final DateTime createdAt;

  final DateTime updatedAt;

  const TransactionHistoryModel({
    required this.id,
    required this.transactionReference,
    required this.transactionType,
    required this.amount,
    required this.commission,
    required this.vat,
    required this.customerName,
    required this.customerPhone,
    required this.networkAccountId,
    required this.performedBy,
    required this.transactionStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransactionHistoryModel.fromJson(Map<String, dynamic> json) {
    return TransactionHistoryModel(
      id: json["id"] ?? 0,

      transactionReference:
          json["transaction_reference"]?.toString() ?? "",

      transactionType:
          json["transaction_type"]?.toString() ?? "",

      amount: double.tryParse(json["amount"].toString()) ?? 0,

      commission:
          double.tryParse(json["commission"].toString()) ?? 0,

      vat: double.tryParse(json["vat"].toString()) ?? 0,

      customerName:
          json["customer_name"]?.toString() ?? "",

      customerPhone:
          json["customer_phone"]?.toString() ?? "",

      networkAccountId:
          int.tryParse(json["network_account_id"].toString()) ?? 0,

      performedBy:
          int.tryParse(json["performed_by"].toString()) ?? 0,

      transactionStatus:
          json["transaction_status"]?.toString() ?? "",

      createdAt: DateTime.parse(json["created_at"]),

      updatedAt: DateTime.parse(json["updated_at"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,

      "transaction_reference": transactionReference,

      "transaction_type": transactionType,

      "amount": amount,

      "commission": commission,

      "vat": vat,

      "customer_name": customerName,

      "customer_phone": customerPhone,

      "network_account_id": networkAccountId,

      "performed_by": performedBy,

      "transaction_status": transactionStatus,

      "created_at": createdAt.toIso8601String(),

      "updated_at": updatedAt.toIso8601String(),
    };
  }

  bool get isSuccess => transactionStatus.toLowerCase() == "success";

  bool get isCancelled => transactionStatus.toLowerCase() == "reversed";

  bool get isPending => transactionStatus.toLowerCase() == "pending";
}