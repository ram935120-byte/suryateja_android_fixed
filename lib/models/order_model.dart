class OrderModel {
  final dynamic id;
  final String companyName;
  final String mobile;
  final String partyName;
  final String quantity;
  final num orderPrice;
  final String variety;
  final String loadingType;
  final String loadingDate;
  final String status;
  final String staffComment;
  final String createdAt;
  final bool todayLoading;

  OrderModel({
    this.id,
    required this.companyName,
    required this.mobile,
    required this.partyName,
    required this.quantity,
    required this.orderPrice,
    required this.variety,
    required this.loadingType,
    required this.loadingDate,
    required this.status,
    required this.staffComment,
    required this.createdAt,
    required this.todayLoading,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'],
        companyName: '${json['company_name'] ?? ''}',
        mobile: '${json['mobile'] ?? ''}',
        partyName: '${json['party_name'] ?? ''}',
        quantity: '${json['quantity'] ?? ''}',
        orderPrice: num.tryParse('${json['order_price'] ?? 0}') ?? 0,
        variety: '${json['variety'] ?? ''}',
        loadingType: '${json['loading_type'] ?? json['comment'] ?? ''}',
        loadingDate: '${json['loading_date'] ?? json['loading_sheet_date'] ?? ''}',
        status: '${json['status'] ?? 'Submitted'}',
        staffComment: '${json['staff_comment'] ?? ''}',
        createdAt: '${json['created_at'] ?? ''}',
        todayLoading: json['today_loading'] == true,
      );
}
