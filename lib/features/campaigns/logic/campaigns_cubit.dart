import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repo/campaigns_repo.dart';

class CampaignsCubit extends Cubit<dynamic> {
  final CampaignsRepo campaignsRepo;

  CampaignsCubit(this.campaignsRepo) : super(null);
}
