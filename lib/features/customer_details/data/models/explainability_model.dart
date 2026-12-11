class ExplainabilityFeature {
  final String featureName;
  final double importance;
  final bool isRiskFactor;

  ExplainabilityFeature({
    required this.featureName,
    required this.importance,
    required this.isRiskFactor,
  });

  factory ExplainabilityFeature.fromJson(Map<String, dynamic> json) {
    return ExplainabilityFeature(
      featureName: json['featureName'] ?? json['name'] ?? '',
      importance: (json['importance'] as num?)?.toDouble() ?? 0.0,
      isRiskFactor: json['isRiskFactor'] ?? true,
    );
  }
}

class ExplainabilityModel {
  final String customerId;
  final double modelScore;
  final List<ExplainabilityFeature> factors;

  ExplainabilityModel({
    required this.customerId,
    required this.modelScore,
    required this.factors,
  });

  factory ExplainabilityModel.fromJson(Map<String, dynamic> json) {
    var rawFactors = json['factors'] as List? ?? [];
    return ExplainabilityModel(
      customerId: json['customerId'] ?? 'Demo 001',
      modelScore: (json['modelScore'] as num?)?.toDouble() ?? 0.91,
      factors: rawFactors
          .map((e) => ExplainabilityFeature.fromJson(e))
          .toList(),
    );
  }
}
