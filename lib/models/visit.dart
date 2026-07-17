class Visit {
  final String id;
  final String placeId;
  final String placeName;
  final String placeCategory;
  final String userId;
  final DateTime visitDate;
  final double rating;
  final String review;
  final String personalNotes;

  const Visit({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.placeCategory,
    required this.userId,
    required this.visitDate,
    required this.rating,
    required this.review,
    required this.personalNotes,
  });

  factory Visit.fromFirestore(String id, Map<String, dynamic> data) {
    return Visit(
      id: id,
      placeId: data['placeId'] ?? '',
      placeName: data['placeName'] ?? '',
      placeCategory: data['placeCategory'] ?? '',
      userId: data['userId'] ?? '',
      visitDate: DateTime.parse(data['visitDate']),
      rating: (data['rating'] ?? 0).toDouble(),
      review: data['review'] ?? '',
      personalNotes: data['personalNotes'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'placeId': placeId,
      'placeName': placeName,
      'placeCategory': placeCategory,
      'userId': userId,
      'visitDate': visitDate.toIso8601String(),
      'rating': rating,
      'review': review,
      'personalNotes': personalNotes,
    };
  }
}