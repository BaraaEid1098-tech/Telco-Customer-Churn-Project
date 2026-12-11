class DashboardSummaryModel {
  final int totalCustomers;
  final double churnRate;
  final int churnedCount;
  final double retentionRate;

  DashboardSummaryModel({
    required this.totalCustomers,
    required this.churnRate,
    required this.churnedCount,
    required this.retentionRate,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      totalCustomers: json['totalCustomers'] ?? 7043,
      churnRate: (json['churnRate'] as num?)?.toDouble() ?? 26.5,
      churnedCount: json['churnedCount'] ?? 1869,
      retentionRate: (json['retentionRate'] as num?)?.toDouble() ?? 73.5,
    );
  }
}
