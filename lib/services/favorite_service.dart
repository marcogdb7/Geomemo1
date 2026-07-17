import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/favorite.dart';
import '../models/place.dart';

class FavoriteService {
  final CollectionReference _favoritesRef =
  FirebaseFirestore.instance.collection('favorites');

  String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;

  // Verifica si un lugar ya es favorito del usuario actual
  Stream<bool> isFavorite(String placeId) {
    final userId = _currentUserId;
    if (userId == null) return Stream.value(false);

    return _favoritesRef
        .where('userId', isEqualTo: userId)
        .where('placeId', isEqualTo: placeId)
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty);
  }

  // Agrega un lugar a favoritos
  Future<void> addFavorite(Place place) async {
    final userId = _currentUserId;
    if (userId == null) return;

    final favorite = Favorite(
      id: '',
      userId: userId,
      placeId: place.id,
      placeName: place.name,
      placeCategory: place.category,
      placeImageUrl: place.imageUrl,
    );

    await _favoritesRef.add(favorite.toFirestore());
  }

  // Quita un lugar de favoritos
  Future<void> removeFavorite(String placeId) async {
    final userId = _currentUserId;
    if (userId == null) return;

    final snapshot = await _favoritesRef
        .where('userId', isEqualTo: userId)
        .where('placeId', isEqualTo: placeId)
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  // ¡LA FUNCIÓN NUEVA QUE FALTABA!
  Future<void> toggleFavorite(Place place, bool isAdding) async {
    if (isAdding) {
      await addFavorite(place);
    } else {
      await removeFavorite(place.id);
    }
  }

  // Lee todos los favoritos del usuario actual en tiempo real
  Stream<List<Favorite>> watchMyFavorites() {
    final userId = _currentUserId;
    if (userId == null) return Stream.value([]);

    return _favoritesRef
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Favorite.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  // Cuenta los favoritos del usuario actual una sola vez
  Future<int> getMyFavoritesCount() async {
    final userId = _currentUserId;
    if (userId == null) return 0;

    final snapshot = await _favoritesRef.where('userId', isEqualTo: userId).get();
    return snapshot.docs.length;
  }
}