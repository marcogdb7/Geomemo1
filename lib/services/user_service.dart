import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

class UserService {
  final CollectionReference _usersRef =
  FirebaseFirestore.instance.collection('users');

  String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;

  // Crea el documento de usuario al registrarse
  Future<void> createUserProfile({
    required String uid,
    required String username,
    required String email,
  }) async {
    final user = AppUser(uid: uid, username: username, email: email);
    await _usersRef.doc(uid).set(user.toFirestore());
  }

  // Lee el perfil del usuario actual en tiempo real
  Stream<AppUser?> watchCurrentUser() {
    final uid = _currentUserId;
    if (uid == null) return Stream.value(null);

    return _usersRef.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return AppUser.fromFirestore(uid, snapshot.data() as Map<String, dynamic>);
    });
  }

  // Actualiza las preferencias del onboarding del usuario actual
  Future<void> savePreferences({
    required List<String> favoriteCategories,
    required double maxDistance,
    required String groupPreference,
    required String visitFrequency,
  }) async {
    final uid = _currentUserId;
    if (uid == null) return;

    await _usersRef.doc(uid).update({
      'favoriteCategories': favoriteCategories,
      'maxDistance': maxDistance,
      'groupPreference': groupPreference,
      'visitFrequency': visitFrequency,
    });
  }

  // Actualiza foto de perfil y/o categoría favorita
  Future<void> updateProfile({
    String? photoUrl,
    String? favoriteCategory,
  }) async {
    final uid = _currentUserId;
    if (uid == null) return;

    final Map<String, dynamic> data = {};
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    if (favoriteCategory != null) data['favoriteCategory'] = favoriteCategory;
    if (data.isEmpty) return;

    await _usersRef.doc(uid).update(data);
  }

  // Actualiza la unidad de distancia preferida ('km' o 'mi')
  Future<void> updateDistanceUnit(String unit) async {
    final uid = _currentUserId;
    if (uid == null) return;
    await _usersRef.doc(uid).update({'distanceUnit': unit});
  }

  // Actualiza el modo de tema preferido ('dark' o 'light')
  Future<void> updateThemeMode(String mode) async {
    final uid = _currentUserId;
    if (uid == null) return;
    await _usersRef.doc(uid).update({'themeMode': mode});
  }
}