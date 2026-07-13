class AdminDashboardModel {
  final AdminTodayPerformance todayPerformance;
  final AdminBusinessStatus businessStatus;
  final AdminWeeklyPerformance weeklyPerformance;
  final AdminFinancialSummary financialSummary;
  final List<AdminRecentActivity> recentActivities;

  AdminDashboardModel({
    required this.todayPerformance,
    required this.businessStatus,
    required this.weeklyPerformance,
    required this.financialSummary,
    required this.recentActivities,
  });

  factory AdminDashboardModel.fromJson(Map<String, dynamic> json) {
    return AdminDashboardModel(
      todayPerformance: AdminTodayPerformance.fromJson(
        json["today_performance"] ?? {},
      ),
      businessStatus: AdminBusinessStatus.fromJson(
        json["business_status"] ?? {},
      ),
      weeklyPerformance: AdminWeeklyPerformance.fromJson(
        json["weekly_performance"] ?? {},
      ),
      financialSummary: AdminFinancialSummary.fromJson(
        json["financial_summary"] ?? {},
      ),
      recentActivities:
          (json["recent_activities"] as List? ?? [])
              .map((e) => AdminRecentActivity.fromJson(e))
              .toList(),
    );
  }
}

class AdminTodayPerformance {
  final int transactions;
  final double revenue;
  final double commission;
  final double expenses;
  final double profit;

  AdminTodayPerformance({
    required this.transactions,
    required this.revenue,
    required this.commission,
    required this.expenses,
    required this.profit,
  });

  factory AdminTodayPerformance.fromJson(Map<String, dynamic> json) {
    return AdminTodayPerformance(
      transactions: json["transactions"] ?? 0,
      revenue: double.tryParse(json["revenue"].toString()) ?? 0,
      commission: double.tryParse(json["commission"].toString()) ?? 0,
      expenses: double.tryParse(json["expenses"].toString()) ?? 0,
      profit: double.tryParse(json["profit"].toString()) ?? 0,
    );
  }
}

class AdminBusinessStatus {
  final int totalUsers;
  final int totalAgents;
  final int totalAssistants;
  final double totalFloat;
  final int notifications;

  AdminBusinessStatus({
    required this.totalUsers,
    required this.totalAgents,
    required this.totalAssistants,
    required this.totalFloat,
    required this.notifications,
  });

  factory AdminBusinessStatus.fromJson(Map<String, dynamic> json) {
    return AdminBusinessStatus(
      totalUsers: json["total_users"] ?? 0,
      totalAgents: json["total_agents"] ?? 0,
      totalAssistants: json["total_assistants"] ?? 0,
      totalFloat: double.tryParse(json["total_float"].toString()) ?? 0,
      notifications: json["notifications"] ?? 0,
    );
  }
}

class AdminWeeklyPerformance {
  final int transactions;
  final double revenue;
  final double commission;
  final double expenses;
  final double profit;

  AdminWeeklyPerformance({
    required this.transactions,
    required this.revenue,
    required this.commission,
    required this.expenses,
    required this.profit,
  });

  factory AdminWeeklyPerformance.fromJson(Map<String, dynamic> json) {
    return AdminWeeklyPerformance(
      transactions: json["transactions"] ?? 0,
      revenue: double.tryParse(json["revenue"].toString()) ?? 0,
      commission: double.tryParse(json["commission"].toString()) ?? 0,
      expenses: double.tryParse(json["expenses"].toString()) ?? 0,
      profit: double.tryParse(json["profit"].toString()) ?? 0,
    );
  }
}

class AdminFinancialSummary {
  final double cash;
  final double floatBalance;
  final double capital;
  final double revenue;
  final double commission;
  final double expenses;
  final double profit;

  AdminFinancialSummary({
    required this.cash,
    required this.floatBalance,
    required this.capital,
    required this.revenue,
    required this.commission,
    required this.expenses,
    required this.profit,
  });

  factory AdminFinancialSummary.fromJson(Map<String, dynamic> json) {
    return AdminFinancialSummary(
      cash: double.tryParse(json["cash"].toString()) ?? 0,
      floatBalance: double.tryParse(json["float"].toString()) ?? 0,
      capital: double.tryParse(json["capital"].toString()) ?? 0,
      revenue: double.tryParse(json["revenue"].toString()) ?? 0,
      commission: double.tryParse(json["commission"].toString()) ?? 0,
      expenses: double.tryParse(json["expenses"].toString()) ?? 0,
      profit: double.tryParse(json["profit"].toString()) ?? 0,
    );
  }
}

class AdminRecentActivity {
  final int id;
  final String title;
  final String description;
  final String module;
  final String user;
  final String role;
  final String createdAt;
  final String icon;
  final String color;

  AdminRecentActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.module,
    required this.user,
    required this.role,
    required this.createdAt,
    required this.icon,
    required this.color,
  });

  factory AdminRecentActivity.fromJson(Map<String, dynamic> json) {
    return AdminRecentActivity(
      id: json["id"] ?? 0,
      title: json["title"] ?? "",
      description: json["description"] ?? "",
      module: json["module"] ?? "",
      user: json["user"] ?? "",
      role: json["role"] ?? "",
      createdAt: json["created_at"] ?? "",
      icon: json["icon"] ?? "",
      color: json["color"] ?? "#2196F3",
    );
  }
}