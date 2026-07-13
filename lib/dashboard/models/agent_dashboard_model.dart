// Dashboard response model
class DashboardModel {
  final TodayPerformance todayPerformance;

  final BusinessStatus businessStatus;

  final WeeklyPerformance weeklyPerformance;

  final FinancialSummary financialSummary;

  final List<RecentActivity> recentActivities;

  DashboardModel({
    required this.todayPerformance,
    required this.businessStatus,
    required this.weeklyPerformance,
    required this.financialSummary,
    required this.recentActivities,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      todayPerformance: TodayPerformance.fromJson(
        json["today_performance"] ?? {},
      ),

      businessStatus: BusinessStatus.fromJson(json["business_status"] ?? {}),

      weeklyPerformance: WeeklyPerformance.fromJson(
        json["weekly_performance"] ?? {},
      ),

      financialSummary: FinancialSummary.fromJson(
        json["financial_summary"] ?? {},
      ),

      recentActivities: (json["recent_activities"] as List? ?? [])
          .map((e) => RecentActivity.fromJson(e))
          .toList(),
    );
  }
}

class DashboardStatistics {
  final int transactionsToday;
  final int expensesToday;
  final int assistants;
  final double cashBalance;
  final double floatBalance;
  final double totalCapital;
  final int notifications;
  final FinancialSummary financialSummary;

  DashboardStatistics({
    required this.transactionsToday,
    required this.expensesToday,
    required this.assistants,
    required this.cashBalance,
    required this.floatBalance,
    required this.totalCapital,
    required this.notifications,
    required this.financialSummary,
  });

  factory DashboardStatistics.fromJson(Map<String, dynamic> json) {
    return DashboardStatistics(
      transactionsToday: json["transactions_today"] ?? 0,
      expensesToday: json["expenses_today"] ?? 0,
      assistants: json["assistants"] ?? 0,
      cashBalance: double.tryParse(json["cash_balance"].toString()) ?? 0.0,
      floatBalance: double.tryParse(json["float_balance"].toString()) ?? 0.0,
      totalCapital: double.tryParse(json["total_capital"].toString()) ?? 0.0,
      notifications: json["notifications"] ?? 0,
      financialSummary: FinancialSummary.fromJson(
        json["financial_summary"] ?? {},
      ),
    );
  }
}

class FinancialSummary {
  final double cash;
  final double floatBalance;
  final double capital;
  final double revenue;
  final double commission;
  final double expenses;
  final double profit;

  FinancialSummary({
    required this.cash,
    required this.floatBalance,
    required this.capital,
    required this.revenue,
    required this.commission,
    required this.expenses,
    required this.profit,
  });

  factory FinancialSummary.fromJson(Map<String, dynamic> json) {
    return FinancialSummary(
      cash: double.tryParse(json["cash"].toString()) ?? 0.0,
      floatBalance: double.tryParse(json["float"].toString()) ?? 0.0,
      capital: double.tryParse(json["capital"].toString()) ?? 0.0,
      revenue: double.tryParse(json["revenue"].toString()) ?? 0.0,
      commission: double.tryParse(json["commission"].toString()) ?? 0.0,
      expenses: double.tryParse(json["expenses"].toString()) ?? 0.0,
      profit: double.tryParse(json["profit"].toString()) ?? 0.0,
    );
  }
}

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

class TodayPerformance {
  final int transactions;

  final double transactionVolume;

  final double revenue;

  final double todayVat;

  final double commission;

  final double expenses;

  final double profit;

  TodayPerformance({
    required this.transactions,
    required this.transactionVolume,
    required this.revenue,
    required this.todayVat,
    required this.commission,
    required this.expenses,
    required this.profit,
  });

  factory TodayPerformance.fromJson(Map<String, dynamic> json) {
    return TodayPerformance(
      transactions: json["transactions"] ?? 0,

      transactionVolume:  double.tryParse(json["transactionVolume"].toString()) ?? 0,

      revenue: double.tryParse(json["revenue"].toString()) ?? 0,

      todayVat: double.tryParse(json["todayVat"].toString()) ?? 0,

      commission: double.tryParse(json["commission"].toString()) ?? 0,

      expenses: double.tryParse(json["expenses"].toString()) ?? 0,

      profit: double.tryParse(json["profit"].toString()) ?? 0,
    );
  }
}

class BusinessStatus {
  final double cash;

  final double floatBalance;

  final double capital;

  final int assistants;

  final int notifications;

  BusinessStatus({
    required this.cash,
    required this.floatBalance,
    required this.capital,
    required this.assistants,
    required this.notifications,
  });

  factory BusinessStatus.fromJson(Map<String, dynamic> json) {
    return BusinessStatus(
      cash: double.tryParse(json["cash"].toString()) ?? 0,

      floatBalance: double.tryParse(json["float"].toString()) ?? 0,

      capital: double.tryParse(json["capital"].toString()) ?? 0,

      assistants: json["assistants"] ?? 0,

      notifications: json["notifications"] ?? 0,
    );
  }
}

// Weekly performance
class WeeklyPerformance {
  final int transactions;

  final double revenue;

  final double commission;

  final double expenses;

  final double profit;

  WeeklyPerformance({
    required this.transactions,
    required this.revenue,
    required this.commission,
    required this.expenses,
    required this.profit,
  });

  factory WeeklyPerformance.fromJson(Map<String, dynamic> json) {
    return WeeklyPerformance(
      transactions: json["transactions"] ?? 0,

      revenue: double.tryParse(json["revenue"].toString()) ?? 0,

      commission: double.tryParse(json["commission"].toString()) ?? 0,

      expenses: double.tryParse(json["expenses"].toString()) ?? 0,

      profit: double.tryParse(json["profit"].toString()) ?? 0,
    );
  }
}
