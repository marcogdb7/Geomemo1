class Tip {
  final int? id;
  final String title;
  final String body;
  final int userId;

  Tip({this.id, required this.title, required this.body, this.userId = 1});

  factory Tip.fromJson(Map<String, dynamic> json) {
    return Tip(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      userId: json['userId'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'userId': userId.toString(),
    };
  }
}