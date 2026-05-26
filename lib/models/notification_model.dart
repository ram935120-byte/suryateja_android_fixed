class NotificationModel {
  final dynamic id;
  final String type;
  final String message;
  final String time;
  final String status;

  NotificationModel({this.id, required this.type, required this.message, required this.time, required this.status});

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
        id: json['id'],
        type: '${json['type'] ?? ''}',
        message: '${json['message'] ?? ''}',
        time: '${json['created_at'] ?? json['time'] ?? ''}',
        status: '${json['status'] ?? ''}',
      );
}
