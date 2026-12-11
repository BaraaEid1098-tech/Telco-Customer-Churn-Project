import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repo/customers_repo.dart';

class CustomersCubit extends Cubit<dynamic> {
  final CustomersRepo customersRepo;

  CustomersCubit(this.customersRepo) : super(null);
}
