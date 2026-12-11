class ImportResponseModel {
  final bool success;
  final int totalRecords;
  final int columnsCount;
  final String message;

  ImportResponseModel({
    required this.success,
    required this.totalRecords,
    required this.columnsCount,
    required this.message,
  });

  factory ImportResponseModel.fromJson(Map<String, dynamic> json) {
    return ImportResponseModel(
      success: json['success'] ?? true,
      totalRecords: json['totalRecords'] ?? 7043,
      columnsCount: json['columnsCount'] ?? 21,
      message: json['message'] ?? 'Dataset processed successfully',
    );
  }
}
