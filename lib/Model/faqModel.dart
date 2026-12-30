
class FaqDataModel {
  bool status;
  String message;
  List<Faqllist> data;

  FaqDataModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory FaqDataModel.fromJson(Map<String, dynamic> json) => FaqDataModel(
    status: json["status"],
    message: json["message"],
    data: List<Faqllist>.from(json["data"].map((x) => Faqllist.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Faqllist {
  String id;
  String title;
  String pgSlug;
  String description;
  String audience;

  Faqllist({
    required this.id,
    required this.title,
    required this.pgSlug,
    required this.description,
    this.audience = '',
  });

  factory Faqllist.fromJson(Map<String, dynamic> json) => Faqllist(
    // Some rows have no slug; the API then sends null.
    id: json["id"]?.toString() ?? '',
    title: json["title"]?.toString() ?? '',
    pgSlug: json["pg_slug"]?.toString() ?? '',
    description: json["description"]?.toString() ?? '',
    audience: json["audience"]?.toString() ?? '',
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "pg_slug": pgSlug,
    "description": description,
  };
}
