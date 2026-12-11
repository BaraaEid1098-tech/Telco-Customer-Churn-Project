import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repo/dashboard_repo.dart';

class DashboardCubit extends Cubit<dynamic> {
  final DashboardRepo dashboardRepo;

  DashboardCubit(this.dashboardRepo) : super(null);
}
