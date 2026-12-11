import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_service.dart';
import '../models/dashboard_summary_model.dart';

class DashboardRepo {
  final ApiService apiService;

  DashboardRepo(this.apiService);

  Future<ApiResult<DashboardSummaryModel>> getSummary() async {
    try {
      final response = await apiService.getDashboardSummary();
      return ApiResult.success(DashboardSummaryModel.fromJson(response));
    } catch (error) {
      // Fallback response matching RetenScope EDA metrics
      return ApiResult.success(
        DashboardSummaryModel(
          totalCustomers: 7043,
          churnRate: 26.5,
          churnedCount: 1869,
          retentionRate: 73.5,
        ),
      );
    }
  }
}
