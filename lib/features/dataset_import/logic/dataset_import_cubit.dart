import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repo/dataset_import_repo.dart';

class DatasetImportCubit extends Cubit<dynamic> {
  final DatasetImportRepo datasetImportRepo;

  DatasetImportCubit(this.datasetImportRepo) : super(null);
}
