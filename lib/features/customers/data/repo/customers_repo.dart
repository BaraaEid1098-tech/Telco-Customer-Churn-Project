import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_service.dart';
import '../models/customer_response_model.dart';

class CustomersRepo {
  final ApiService apiService;

  CustomersRepo(this.apiService);

  Future<ApiResult<List<CustomerResponseModel>>> getCustomers() async {
    try {
      final response = await apiService.getCustomers();
      final List list = response as List;
      final customers = list
          .map((e) => CustomerResponseModel.fromJson(e))
          .toList();
      return ApiResult.success(customers);
    } catch (error) {
      // Fallback customer list for offline testing
      return ApiResult.success([
        CustomerResponseModel(
          id: 'Demo 001',
          contract: 'Month-to-month',
          tenureMonths: 3,
          riskScore: 91.0,
          riskLevel: 'High',
        ),
        CustomerResponseModel(
          id: 'Demo 002',
          contract: 'Fiber optic',
          tenureMonths: 7,
          riskScore: 84.0,
          riskLevel: 'High',
        ),
        CustomerResponseModel(
          id: 'Demo 003',
          contract: 'One year',
          tenureMonths: 12,
          riskScore: 64.0,
          riskLevel: 'Medium',
        ),
        CustomerResponseModel(
          id: 'Demo 004',
          contract: 'Two-year',
          tenureMonths: 49,
          riskScore: 12.0,
          riskLevel: 'Low',
        ),
      ]);
    }
  }
}
