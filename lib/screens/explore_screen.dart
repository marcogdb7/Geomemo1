import 'package:flutter/material.dart';
import '../models/place.dart';
import '../services/place_service.dart';
import 'place_detail_screen.dart';
import 'register_place_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  final PlaceService _placeService = PlaceService();
  String _selectedCategory = 'Restaurantes';
  String _searchQuery = '';

  final List<Map<String, dynamic>> _categories = const [
    {'label': 'Restaurantes', 'icon': Icons.restaurant},
    {'label': 'Turismo', 'icon': Icons.location_city},
    {'label': 'Compras', 'icon': Icons.shopping_bag},
    {'label': 'Hospedaje', 'icon': Icons.hotel},
    {'label': 'Cafeterias', 'icon': Icons.local_cafe},
    {'label': 'Entretenimiento', 'icon': Icons.theater_comedy},
    {'label': 'Otros', 'icon': Icons.more_horiz},
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Cuando el usuario está buscando, ignoramos el filtro de categoría
    // para que pueda encontrar cualquier lugar por nombre.
    final bool isSearching = _searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.tealAccent,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegisterPlaceScreen()),
          );
        },
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'GeoMemo',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Recomendado para ti',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  hintText: 'Buscar Lugares...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => _searchController.clear(),
                  )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Ocultamos las categorías mientras se está buscando por texto,
              // ya que la búsqueda ignora la categoría seleccionada.
              if (!isSearching) ...[
                const Text(
                  'Categorias',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 70,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category['label'];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = category['label'];
                          });
                        },
                        child: Container(
                          width: 64,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.tealAccent.withOpacity(0.3)
                                : const Color(0xFF2A2A2A),
                            borderRadius: BorderRadius.circular(8),
                            border: isSelected
                                ? Border.all(color: Colors.tealAccent)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(category['icon'], color: Colors.white, size: 22),
                              const SizedBox(height: 4),
                              Text(
                                category['label'],
                                style: const TextStyle(color: Colors.white, fontSize: 10),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],

              Text(
                isSearching ? 'Resultados para "$_searchQuery"' : 'Lugares Cercanos',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),

              // Lista de lugares en tiempo real desde Firestore
              StreamBuilder<List<Place>>(
                stream: _placeService.watchAllPlaces(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.tealAccent),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'Error al cargar lugares: ${snapshot.error}',
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    );
                  }

                  final allPlaces = snapshot.data ?? [];

                  final filteredPlaces = isSearching
                      ? allPlaces
                      .where((place) => place.name.toLowerCase().contains(_searchQuery))
                      .toList()
                      : allPlaces
                      .where((place) => place.category == _selectedCategory)
                      .toList();

                  if (filteredPlaces.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        isSearching
                            ? 'No encontramos lugares que coincidan con "$_searchQuery".'
                            : 'No hay lugares en esta categoría todavía. ¡Sé el primero en registrar uno!',
                        style: const TextStyle(color: Colors.white54),
                      ),
                    );
                  }

                  return Column(
                    children: filteredPlaces.map((place) => _buildPlaceCard(place)).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceCard(Place place) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PlaceDetailScreen(place: place)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(8),
              ),
              child: place.imageUrl.isNotEmpty
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  place.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.place, color: Colors.white54),
                ),
              )
                  : const Icon(Icons.place, color: Colors.white54),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      Text(
                        ' ${place.rating}',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        place.category,
                        style: const TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}