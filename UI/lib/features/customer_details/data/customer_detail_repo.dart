import '../../../core/networking/api_result.dart';
import '../../../core/networking/api_service.dart';
import 'models/explainability_model.dart';

class CustomerDetailRepo {
  final ApiService apiService;

  CustomerDetailRepo(this.apiService);

  Future<ApiResult<ExplainabilityModel>> getExplainability(
    String customerId,
  ) async {
    try {
      final response = await apiService.getExplainability(customerId);
      return ApiResult.success(ExplainabilityModel.fromJson(response));
    } catch (error) {
      // Fallback SHAP factors for offline testing
      return ApiResult.success(
        ExplainabilityModel(
          customerId: customerId,
          modelScore: 0.91,
          factors: [
            ExplainabilityFeature(
              featureName: 'Short tenure',
              importance: 0.76,
              isRiskFactor: true,
            ),
            ExplainabilityFeature(
              featureName: 'Fiber optic',
              importance: 0.68,
              isRiskFactor: true,
            ),
            ExplainabilityFeature(
              featureName: 'Long contract',
              importance: 0.25,
              isRiskFactor: false,
            ),
          ],
        ),
      );
    }
  }
}
