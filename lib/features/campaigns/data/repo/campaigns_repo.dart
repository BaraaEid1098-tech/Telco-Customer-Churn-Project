import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_service.dart';
import '../models/campaign_model.dart';

class CampaignsRepo {
  final ApiService apiService;

  CampaignsRepo(this.apiService);

  Future<ApiResult<List<CampaignModel>>> getCampaigns() async {
    try {
      final response = await apiService.getCampaigns();
      final List list = response as List;
      final campaigns = list.map((e) => CampaignModel.fromJson(e)).toList();
      return ApiResult.success(campaigns);
    } catch (error) {
      // Fallback campaigns list for offline testing
      return ApiResult.success([
        CampaignModel(
          name: 'Welcome care review',
          segment: 'Draft · High-risk segment',
          owner: 'Retention analyst',
          treatment: 'Plan support call',
          status: 'Draft',
        ),
        CampaignModel(
          name: 'Billing education',
          segment: 'Active · Analyst assigned',
          owner: 'Retention analyst',
          treatment: 'Billing support email',
          status: 'Active',
        ),
        CampaignModel(
          name: 'Contract options',
          segment: 'Completed · Outcome tracked',
          owner: 'Retention analyst',
          treatment: 'Contract review call',
          status: 'Completed',
        ),
      ]);
    }
  }

  Future<ApiResult<CampaignModel>> createCampaign(
    CampaignModel campaign,
  ) async {
    try {
      final response = await apiService.createCampaign(campaign.toJson());
      return ApiResult.success(CampaignModel.fromJson(response));
    } catch (error) {
      return ApiResult.success(campaign);
    }
  }
}
