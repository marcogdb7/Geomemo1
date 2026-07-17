class AppUser {
  final String uid;
  final String username;
  final String email;
  final List<String> favoriteCategories;
  final double maxDistance;
  final String groupPreference;
  final String visitFrequency;
  final String photoUrl;
  final String favoriteCategory;
  final String distanceUnit; // 'km' o 'mi'
  final String themeMode; // 'dark' o 'light'

  const AppUser({
    required this.uid,
    required this.username,
    required this.email,
    this.favoriteCategories = const [],
    this.maxDistance = 5,
    this.groupPreference = '',
    this.visitFrequency = '',
    this.photoUrl = '',
    this.favoriteCategory = '',
    this.distanceUnit = 'km',
    this.themeMode = 'dark',
  });

  factory AppUser.fromFirestore(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      favoriteCategories: List<String>.from(data['favoriteCategories'] ?? []),
      maxDistance: (data['maxDistance'] ?? 5).toDouble(),
      groupPreference: data['groupPreference'] ?? '',
      visitFrequency: data['visitFrequency'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
      favoriteCategory: data['favoriteCategory'] ?? '',
      distanceUnit: data['distanceUnit'] ?? 'km',
      themeMode: data['themeMode'] ?? 'dark',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'username': username,
      'email': email,
      'favoriteCategories': favoriteCategories,
      'maxDistance': maxDistance,
      'groupPreference': groupPreference,
      'visitFrequency': visitFrequency,
      'photoUrl': photoUrl,
      'favoriteCategory': favoriteCategory,
      'distanceUnit': distanceUnit,
      'themeMode': themeMode,
    };
  }
}