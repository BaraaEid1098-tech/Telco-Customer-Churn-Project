import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/customer_detail_repo.dart';

class CustomerDetailCubit extends Cubit<dynamic> {
  final CustomerDetailRepo customerDetailRepo;

  CustomerDetailCubit(this.customerDetailRepo) : super(null);
}
