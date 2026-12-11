import 'package:dio/dio.dart';

import 'api_constants.dart';

class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  Future<dynamic> login(Map<String, dynamic> data) async {
    final response = await _dio.post(ApiConstants.login, data: data);
    return response.data;
  }

  Future<dynamic> getDashboardSummary() async {
    final response = await _dio.get(ApiConstants.dashboardSummary);
    return response.data;
  }

  Future<dynamic> getDashboardDrivers() async {
    final response = await _dio.get(ApiConstants.dashboardDrivers);
    return response.data;
  }

  Future<dynamic> getCustomers() async {
    final response = await _dio.get(ApiConstants.customers);
    return response.data;
  }

  Future<dynamic> getCustomerById(String id) async {
    final response = await _dio.get('${ApiConstants.customers}/$id');
    return response.data;
  }

  Future<dynamic> getExplainability(String customerId) async {
    final response = await _dio.get('api/predictions/explain/$customerId');
    return response.data;
  }

  Future<dynamic> uploadDataset(FormData formData) async {
    final response = await _dio.post(ApiConstants.importUpload, data: formData);
    return response.data;
  }

  Future<dynamic> getCampaigns() async {
    final response = await _dio.get(ApiConstants.campaigns);
    return response.data;
  }

  Future<dynamic> createCampaign(Map<String, dynamic> data) async {
    final response = await _dio.post(ApiConstants.campaigns, data: data);
    return response.data;
  }
}
