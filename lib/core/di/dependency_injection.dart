import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../features/campaigns/data/repo/campaigns_repo.dart';
import '../../features/campaigns/logic/campaigns_cubit.dart';
import '../../features/customer_details/data/customer_detail_repo.dart';
import '../../features/customer_details/logic/customer_detail_cubit.dart';
import '../../features/customers/data/repo/customers_repo.dart';
import '../../features/customers/logic/customers_cubit.dart';
import '../../features/dashboard/data/repo/dashboard_repo.dart';
import '../../features/dashboard/logic/dashboard_cubit.dart';
import '../../features/dataset_import/data/repo/dataset_import_repo.dart';
import '../../features/dataset_import/logic/dataset_import_cubit.dart';
import '../../features/login/data/login_repo.dart';
import '../../features/login/logic/login_cubit.dart';
import '../networking/api_service.dart';
import '../networking/dio_factory.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupGetIt() async {
  Dio dio = DioFactory.getDio();
  getIt.registerLazySingleton<ApiService>(() => ApiService(dio));

  // 1. Login
  getIt.registerLazySingleton<LoginRepo>(() => LoginRepo(getIt()));
  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt()));

  // 2. Dashboard
  getIt.registerLazySingleton<DashboardRepo>(() => DashboardRepo(getIt()));
  getIt.registerFactory<DashboardCubit>(() => DashboardCubit(getIt()));

  // 3. Customers
  getIt.registerLazySingleton<CustomersRepo>(() => CustomersRepo(getIt()));
  getIt.registerFactory<CustomersCubit>(() => CustomersCubit(getIt()));

  // 4. Customer Details
  getIt.registerLazySingleton<CustomerDetailRepo>(
    () => CustomerDetailRepo(getIt()),
  );
  getIt.registerFactory<CustomerDetailCubit>(
    () => CustomerDetailCubit(getIt()),
  );

  // 5. Dataset Import
  getIt.registerLazySingleton<DatasetImportRepo>(
    () => DatasetImportRepo(getIt()),
  );
  getIt.registerFactory<DatasetImportCubit>(() => DatasetImportCubit(getIt()));

  // 6. Campaigns
  getIt.registerLazySingleton<CampaignsRepo>(() => CampaignsRepo(getIt()));
  getIt.registerFactory<CampaignsCubit>(() => CampaignsCubit(getIt()));
}
