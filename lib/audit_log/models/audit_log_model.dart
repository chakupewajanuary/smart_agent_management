class AuditLogModel {
  final int id;
  final int userId;
  final String fullname;
  final String action;
  final String moduleName;
  final String? description;
  final String? ipAddress;
  final String createdAt;

  AuditLogModel({
    required this.id,
    required this.userId,
    required this.fullname,
    required this.action,
    required this.moduleName,
    this.description,
    this.ipAddress,
    required this.createdAt,
  });

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: json['id'],
      userId: json['user_id'],
      fullname: json['user']?['fullname'] ?? '',
      action: json['action'] ?? '',
      moduleName: json['module_name'] ?? '',
      description: json['description'],
      ipAddress: json['ip_address'],
      createdAt: json['created_at'] ?? '',
    );
  }
}