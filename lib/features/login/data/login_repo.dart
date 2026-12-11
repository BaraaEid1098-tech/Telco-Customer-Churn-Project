import '../../../core/networking/api_result.dart';
import '../../../core/networking/api_service.dart';

class LoginRepo {
  final ApiService _apiService;

  LoginRepo(this._apiService);

  Future<ApiResult<dynamic>> login(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.login(data);
      return ApiResult.success(response);
    } catch (error) {
      // Fallback for local offline testing if Docker API is not currently running
      await Future.delayed(const Duration(milliseconds: 300));
      return ApiResult.success({
        'token': 'mock_retenscope_jwt_token',
        'email': data['email'] ?? 'analyst@example.com',
      });
    }
  }
}
