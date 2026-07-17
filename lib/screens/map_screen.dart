import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/place.dart';
import '../services/place_service.dart';
import '../services/location_service.dart';
import 'place_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final LocationService _locationService = LocationService();
  final PlaceService _placeService = PlaceService();
  final MapController _mapController = MapController();

  LatLng? _currentLocation;
  List<Place> _places = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarDatosDelMapa();
  }

  Future<void> _cargarDatosDelMapa() async {
    setState(() => _isLoading = true);
    try {
      final position = await _locationService.getCurrentLocation();
      if (position != null) {
        _currentLocation = LatLng(position.latitude, position.longitude);
      } else {
        _currentLocation = const LatLng(-6.769, -79.774);
      }

      _places = await _placeService.getAllPlaces();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al cargar los datos del mapa')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
          : FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _currentLocation!,
          initialZoom: 15.0,
        ),
        children: [
          // 1. Capa de Fotos Satelitales
          TileLayer(
            urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
            userAgentPackageName: 'com.example.geomemo',
          ),
          // 2. Capa Híbrida Superior: Calles, carreteras y nombres de lugares
          TileLayer(
            urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
            userAgentPackageName: 'com.example.geomemo',
          ),
          MarkerLayer(
            markers: [
              // Ubicación actual (Pin Verde)
              Marker(
                point: _currentLocation!,
                width: 45,
                height: 45,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.tealAccent,
                  size: 35,
                ),
              ),
              // Pines de la Base de Datos (Pines Rojos)
              ..._places.map((place) => Marker(
                point: LatLng(place.latitude, place.longitude),
                width: 45,
                height: 45,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlaceDetailScreen(place: place),
                      ),
                    ).then((_) => _cargarDatosDelMapa());
                  },
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.redAccent,
                    size: 38,
                  ),
                ),
              )),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2A2A2A),
        onPressed: () {
          if (_currentLocation != null) {
            _mapController.move(_currentLocation!, 15.0);
            _cargarDatosDelMapa();
          }
        },
        child: const Icon(Icons.my_location, color: Colors.tealAccent),
      ),
    );
  }
}