class MediatorModel {
  final dynamic id;
  final String mobile;
  final String companyName;
  final String status;
  final String verificationStatus;
  final String verificationNotes;
  final bool canViewRates;
  final String createdAt;

  MediatorModel({
    this.id,
    required this.mobile,
    required this.companyName,
    required this.status,
    required this.verificationStatus,
    required this.verificationNotes,
    required this.canViewRates,
    required this.createdAt,
  });

  factory MediatorModel.fromJson(Map<String, dynamic> json) => MediatorModel(
        id: json['id'],
        mobile: '${json['mobile'] ?? ''}',
        companyName: '${json['company_name'] ?? json['companyName'] ?? ''}',
        status: '${json['status'] ?? ''}',
        verificationStatus: '${json['verification_status'] ?? ''}',
        verificationNotes: '${json['verification_notes'] ?? ''}',
        canViewRates: json['can_view_rates'] != false,
        createdAt: '${json['created_at'] ?? ''}',
      );
}
