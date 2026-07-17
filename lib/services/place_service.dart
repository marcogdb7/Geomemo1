import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/place.dart';

class PlaceService {

  final CollectionReference _placesRef =
  FirebaseFirestore.instance.collection('places');

  String? get _currentUserId => FirebaseAuth.instance.currentUser?.uid;

  // 1. Agregar un nuevo lugar a la base de datos
  Future<void> addPlace(Place place) async {
    final userId = _currentUserId;
    if (userId == null) throw Exception('Usuario no autenticado');

    await _placesRef.add({
      'name': place.name,
      'category': place.category,
      'description': place.description,
      'latitude': place.latitude,
      'longitude': place.longitude,
      'ratingSum': place.ratingSum,
      'ratingCount': place.ratingCount,
      'distanceKm': place.distanceKm,
      'imageUrl': place.imageUrl, // <-- FIX: antes no se guardaba
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 2. Eliminar un lugar por su ID
  Future<void> deletePlace(String placeId) async {
    await _placesRef.doc(placeId).delete();
  }

  // 3. Actualizar la calificación promedio de un lugar cuando alguien lo visita
  Future<void> addRatingToPlace(String placeId, double rating) async {
    final docRef = _placesRef.doc(placeId);

    // Usamos una transacción para que las matemáticas no fallen si 2 personas califican al mismo tiempo
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        throw Exception('El lugar no existe');
      }

      final data = snapshot.data() as Map<String, dynamic>;
      final double currentSum = (data['ratingSum'] ?? 0).toDouble();
      final int currentCount = data['ratingCount'] ?? 0;

      transaction.update(docRef, {
        'ratingSum': currentSum + rating,
        'ratingCount': currentCount + 1,
      });
    });
  }

  // 4. Obtener TODOS los lugares registrados (Se usa en el mapa dinámico)
  Future<List<Place>> getAllPlaces() async {
    final snapshot = await _placesRef.get();

    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;

      return Place(
        id: doc.id,
        name: data['name'] ?? '',
        category: data['category'] ?? '',
        ratingSum: (data['ratingSum'] ?? 0).toDouble(),
        ratingCount: data['ratingCount'] ?? 0,
        distanceKm: (data['distanceKm'] ?? 0).toDouble(),
        description: data['description'] ?? '',
        latitude: (data['latitude'] ?? 0).toDouble(),
        longitude: (data['longitude'] ?? 0).toDouble(),
        imageUrl: data['imageUrl'] ?? '', // <-- FIX: antes no se leía
      );
    }).toList();
  }

  // 5. Leer todos los lugares en tiempo real (Stream)
  Stream<List<Place>> watchAllPlaces() {
    return _placesRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;

        return Place(
          id: doc.id,
          name: data['name'] ?? '',
          category: data['category'] ?? '',
          ratingSum: (data['ratingSum'] ?? 0).toDouble(),
          ratingCount: data['ratingCount'] ?? 0,
          distanceKm: (data['distanceKm'] ?? 0).toDouble(),
          description: data['description'] ?? '',
          latitude: (data['latitude'] ?? 0).toDouble(),
          longitude: (data['longitude'] ?? 0).toDouble(),
          imageUrl: data['imageUrl'] ?? '', // <-- FIX: antes no se leía
        );
      }).toList();
    });
  }
}