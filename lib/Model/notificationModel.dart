
class NotificationModel {
  bool status;
  String message;
  List<NotifivationList> data;

  NotificationModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
    status: json["status"],
    message: json["message"],
    data: List<NotifivationList>.from(json["data"].map((x) => NotifivationList.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class NotifivationList {
  String? id;
  String? title;
  String? message;
  String? bookingId;
  String? addedNotifyDate;

  NotifivationList({
    this.id,
    this.title,
    this.message,
    this.bookingId,
    this.addedNotifyDate,
  });

  factory NotifivationList.fromJson(Map<String, dynamic> json) => NotifivationList(
    id: json["id"]?.toString(),
    title: json["title"]?.toString(),
    message: json["message"]?.toString(),
    bookingId: json["booking_id"]?.toString(),
    addedNotifyDate: json["added_notify_date"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "message": message,
    "booking_id": bookingId,
    "added_notify_date": addedNotifyDate,
  };
}
