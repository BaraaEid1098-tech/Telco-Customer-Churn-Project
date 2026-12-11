class CampaignModel {
  final String? id;
  final String name;
  final String segment;
  final String owner;
  final String treatment;
  final String status;

  CampaignModel({
    this.id,
    required this.name,
    required this.segment,
    required this.owner,
    required this.treatment,
    required this.status,
  });

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    return CampaignModel(
      id: json['id']?.toString(),
      name: json['name'] ?? 'Subscriber care follow-up',
      segment: json['segment'] ?? 'High-score customers · demo',
      owner: json['owner'] ?? 'Retention analyst',
      treatment: json['treatment'] ?? 'Plan support call',
      status: json['status'] ?? 'Draft',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'segment': segment,
    'owner': owner,
    'treatment': treatment,
    'status': status,
  };
}
