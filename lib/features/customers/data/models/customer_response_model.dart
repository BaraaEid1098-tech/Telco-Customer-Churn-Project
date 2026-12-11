class CustomerResponseModel {
  final String id;
  final String contract;
  final int tenureMonths;
  final double riskScore;
  final String riskLevel;

  CustomerResponseModel({
    required this.id,
    required this.contract,
    required this.tenureMonths,
    required this.riskScore,
    required this.riskLevel,
  });

  factory CustomerResponseModel.fromJson(Map<String, dynamic> json) {
    return CustomerResponseModel(
      id: json['id'] ?? json['customerId'] ?? 'Demo 001',
      contract: json['contract'] ?? 'Month-to-month',
      tenureMonths: json['tenureMonths'] ?? json['tenure'] ?? 3,
      riskScore: (json['riskScore'] as num?)?.toDouble() ?? 91.0,
      riskLevel: json['riskLevel'] ?? 'High',
    );
  }
}
