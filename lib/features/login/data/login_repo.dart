import '../../../core/networking/api_error_handler.dart';
import '../../../core/networking/api_result.dart';
import '../../../core/networking/api_service.dart';

class LoginRepo {
  // ignore: unused_field
  final ApiService _apiService;

  LoginRepo(this._apiService);

  Future<ApiResult<dynamic>> login(Map<String, dynamic> data) async {
    try {
      // Simulated login response until backend integration is ready
      await Future.delayed(const Duration(milliseconds: 500));
      return ApiResult.success({
        'token': 'simulated_mock_token',
        'email': data['email'],
      });
    } catch (error) {
      return ApiResult.failure(ErrorHandler.handle(error));
    }
  }
}
