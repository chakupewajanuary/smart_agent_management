class TransactionRequest {

  final int networkAccountId;
  final String agentCode;
  final String networkName;
  final String customerPhone;
  final String serviceType;
  final String? billType;
  final String amount;
  final String token;

  TransactionRequest({
    required this.networkAccountId,
    required this.agentCode,
    required this.networkName,
    required this.customerPhone,
    required this.serviceType,
    this.billType,
    required this.amount,
    required this.token,
  });

}