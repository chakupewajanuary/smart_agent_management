// ===============================
// ASSISTANT DASHBOARD MODEL
// ===============================

class AssistantDashboardModel {
  final TodayPerformance todayPerformance;
  final WorkStatus workStatus;
  final ExpenseSummary expenseSummary;
  final WeeklyPerformance weeklyPerformance;
  final List<RecentActivity> recentActivities;

  AssistantDashboardModel({
    required this.todayPerformance,
    required this.workStatus,
    required this.expenseSummary,
    required this.weeklyPerformance,
    required this.recentActivities,
  });

  factory AssistantDashboardModel.fromJson(Map<String, dynamic> json) {
    return AssistantDashboardModel(
      todayPerformance: TodayPerformance.fromJson(
        json["today_performance"] ?? {},
      ),
      workStatus: WorkStatus.fromJson(
        json["work_status"] ?? {},
      ),
      expenseSummary: ExpenseSummary.fromJson(
        json["expense_summary"] ?? {},
      ),
      weeklyPerformance: WeeklyPerformance.fromJson(
        json["weekly_performance"] ?? {},
      ),
      recentActivities: (json["recent_activities"] as List? ?? [])
          .map((e) => RecentActivity.fromJson(e))
          .toList(),
    );
  }
}

// ===============================
// TODAY PERFORMANCE
// ===============================

class TodayPerformance {
  final int transactions;
  final double revenue;
  final double commission;
  final int expenses;
  final double profit;

  TodayPerformance({
    required this.transactions,
    required this.revenue,
    required this.commission,
    required this.expenses,
    required this.profit,
  });

  factory TodayPerformance.fromJson(Map<String, dynamic> json) {
    return TodayPerformance(
      transactions: json["transactions"] ?? 0,
      revenue: double.tryParse(json["revenue"].toString()) ?? 0,
      commission: double.tryParse(json["commission"].toString()) ?? 0,
      expenses: json["expenses"] ?? 0,
      profit: double.tryParse(json["profit"].toString()) ?? 0,
    );
  }
}

// ===============================
// WORK STATUS
// ===============================

class WorkStatus {
  final double availableFloat;
  final int pendingExpenses;
  final int approvedExpenses;
  final int rejectedExpenses;
  final int notifications;

  WorkStatus({
    required this.availableFloat,
    required this.pendingExpenses,
    required this.approvedExpenses,
    required this.rejectedExpenses,
    required this.notifications,
  });

  factory WorkStatus.fromJson(Map<String, dynamic> json) {
    return WorkStatus(
      availableFloat:double.tryParse(json["available_float"].toString()) ?? 0,
      pendingExpenses: json["pending_expenses"] ?? 0,
      approvedExpenses: json["approved_expenses"] ?? 0,
      rejectedExpenses: json["rejected_expenses"] ?? 0,
      notifications: json["notifications"] ?? 0,
    );
  }
}

// ===============================
// EXPENSE SUMMARY
// ===============================

class ExpenseSummary {
  final double pendingAmount;
  final double approvedAmount;
  final double rejectedAmount;
  final double todayAmount;

  ExpenseSummary({
    required this.pendingAmount,
    required this.approvedAmount,
    required this.rejectedAmount,
    required this.todayAmount,
  });

  factory ExpenseSummary.fromJson(Map<String, dynamic> json) {
    return ExpenseSummary(
      pendingAmount:
          double.tryParse(json["pending_amount"].toString()) ?? 0,
      approvedAmount:
          double.tryParse(json["approved_amount"].toString()) ?? 0,
      rejectedAmount:
          double.tryParse(json["rejected_amount"].toString()) ?? 0,
      todayAmount:
          double.tryParse(json["today_amount"].toString()) ?? 0,
    );
  }
}

// ===============================
// WEEKLY PERFORMANCE
// ===============================

class WeeklyPerformance {
  final int transactions;
  final double revenue;
  final double commission;

  WeeklyPerformance({
    required this.transactions,
    required this.revenue,
    required this.commission,
  });

  factory WeeklyPerformance.fromJson(Map<String, dynamic> json) {
    return WeeklyPerformance(
      transactions: json["transactions"] ?? 0,
      revenue: double.tryParse(json["revenue"].toString()) ?? 0,
      commission: double.tryParse(json["commission"].toString()) ?? 0,
    );
  }
}

// ===============================
// RECENT ACTIVITIES
// ===============================

class RecentActivity {
  final int id;
  final String title;
  final String description;
  final String module;
  final String user;
  final String role;
  final String createdAt;
  final String icon;
  final String color;

  RecentActivity({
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

  factory RecentActivity.fromJson(Map<String, dynamic> json) {
    return RecentActivity(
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

