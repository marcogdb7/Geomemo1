class Favorite {
  final String id;
  final String userId;
  final String placeId;
  final String placeName;
  final String placeCategory;
  final String placeImageUrl;

  const Favorite({
    required this.id,
    required this.userId,
    required this.placeId,
    required this.placeName,
    required this.placeCategory,
    required this.placeImageUrl,
  });

  factory Favorite.fromFirestore(String id, Map<String, dynamic> data) {
    return Favorite(
      id: id,
      userId: data['userId'] ?? '',
      placeId: data['placeId'] ?? '',
      placeName: data['placeName'] ?? '',
      placeCategory: data['placeCategory'] ?? '',
      placeImageUrl: data['placeImageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'placeId': placeId,
      'placeName': placeName,
      'placeCategory': placeCategory,
      'placeImageUrl': placeImageUrl,
    };
  }
}