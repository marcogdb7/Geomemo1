class Place {
  final String id;
  final String name;
  final String category;
  final double ratingSum;
  final int ratingCount;
  final double distanceKm;
  final String description;
  final double latitude;
  final double longitude;
  final String imageUrl;
  final bool isFavorite;

  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.ratingSum,
    required this.ratingCount,
    required this.distanceKm,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.imageUrl = '',
    this.isFavorite = false,
  });

  double get rating => ratingCount > 0 ? ratingSum / ratingCount : 0;

  Place copyWith({bool? isFavorite, double? distanceKm}) {
    return Place(
      id: id,
      name: name,
      category: category,
      ratingSum: ratingSum,
      ratingCount: ratingCount,
      distanceKm: distanceKm ?? this.distanceKm,
      description: description,
      latitude: latitude,
      longitude: longitude,
      imageUrl: imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  factory Place.fromFirestore(String id, Map<String, dynamic> data) {
    return Place(
      id: id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      ratingSum: (data['ratingSum'] ?? 0).toDouble(),
      ratingCount: (data['ratingCount'] ?? 0).toInt(),
      distanceKm: 0,
      description: data['description'] ?? '',
      latitude: (data['latitude'] ?? 0).toDouble(),
      longitude: (data['longitude'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'ratingSum': ratingSum,
      'ratingCount': ratingCount,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'imageUrl': imageUrl,
    };
  }
}