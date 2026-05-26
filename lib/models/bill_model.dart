class BillModel {
  final dynamic id;
  final String billNo;
  final String billDate;
  final String fileUrl;
  final String notes;
  final String fileName;
  final String companyName;
  final String mobile;
  final String uploadedAt;

  BillModel({
    this.id,
    required this.billNo,
    required this.billDate,
    required this.fileUrl,
    required this.notes,
    required this.fileName,
    required this.companyName,
    required this.mobile,
    required this.uploadedAt,
  });

  factory BillModel.fromJson(Map<String, dynamic> json) {
    final url = '${json['file_url'] ?? ''}';
    final rawName = url.split('/').isNotEmpty ? url.split('/').last.split('?').first : 'Bill_Copy';
    return BillModel(
      id: json['id'],
      billNo: '${json['bill_number'] ?? ''}',
      billDate: '${json['bill_date'] ?? ''}',
      fileUrl: url,
      notes: '${json['notes'] ?? ''}',
      companyName: '${json['company_name'] ?? ''}',
      mobile: '${json['mobile'] ?? ''}',
      uploadedAt: '${json['uploaded_at'] ?? ''}',
      fileName: Uri.decodeComponent(rawName),
    );
  }
}
