class SavingsGroup {
  final String id;
  final String name;
  final String? description;
  final String groupType;
  final String status;
  final String? createdBy;
  final double contributionAmount;
  final String currency;
  final String contributionFrequency;
  final String meetingFrequency;
  final String? meetingDay;
  final String? meetingTime;
  final String? meetingLocation;
  final int totalMembers;
  final double totalSavings;
  final double? targetAmount;
  final DateTime startDate;
  final DateTime? endDate;
  final String? rules;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double membershipFeeAmount;
  final double serviceChargeAmount;
  final double sharePrice;

  SavingsGroup({
    required this.id,
    required this.name,
    this.description,
    required this.groupType,
    required this.status,
    this.createdBy,
    required this.contributionAmount,
    required this.currency,
    required this.contributionFrequency,
    required this.meetingFrequency,
    this.meetingDay,
    this.meetingTime,
    this.meetingLocation,
    required this.totalMembers,
    required this.totalSavings,
    this.targetAmount,
    required this.startDate,
    this.endDate,
    this.rules,
    this.avatarUrl,
    required this.createdAt,
    required this.updatedAt,
    this.membershipFeeAmount = 10000.0,
    this.serviceChargeAmount = 10000.0,
    this.sharePrice = 10000.0,
  });

  factory SavingsGroup.fromJson(Map<String, dynamic> json) {
    return SavingsGroup(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      groupType: json['group_type'] as String,
      status: json['status'] as String,
      createdBy: json['created_by'] as String?,
      contributionAmount: (json['contribution_amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'UGX',
      contributionFrequency: json['contribution_frequency'] as String,
      meetingFrequency: json['meeting_frequency'] as String,
      meetingDay: json['meeting_day'] as String?,
      meetingTime: json['meeting_time'] as String?,
      meetingLocation: json['meeting_location'] as String?,
      totalMembers: json['total_members'] as int? ?? 0,
      totalSavings: (json['total_savings'] as num?)?.toDouble() ?? 0,
      targetAmount: (json['target_amount'] as num?)?.toDouble(),
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String)
          : null,
      rules: json['rules'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      membershipFeeAmount:
          (json['membership_fee_amount'] as num?)?.toDouble() ?? 10000.0,
      serviceChargeAmount:
          (json['service_charge_amount'] as num?)?.toDouble() ?? 10000.0,
      sharePrice: (json['share_price'] as num?)?.toDouble() ?? 10000.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'group_type': groupType,
      'status': status,
      'created_by': createdBy,
      'contribution_amount': contributionAmount,
      'currency': currency,
      'contribution_frequency': contributionFrequency,
      'meeting_frequency': meetingFrequency,
      'meeting_day': meetingDay,
      'meeting_time': meetingTime,
      'meeting_location': meetingLocation,
      'total_members': totalMembers,
      'total_savings': totalSavings,
      'target_amount': targetAmount,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'rules': rules,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'membership_fee_amount': membershipFeeAmount,
      'service_charge_amount': serviceChargeAmount,
      'share_price': sharePrice,
    };
  }
}
