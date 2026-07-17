import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/location_service.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  LatLng? _selectedLocation;
  LatLng _initialLocation = const LatLng(-6.769, -79.774);
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    final pos = await LocationService().getCurrentLocation();
    if (pos != null && mounted) {
      setState(() {
        _initialLocation = LatLng(pos.latitude, pos.longitude);
        _selectedLocation = _initialLocation;
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        title: const Text('Toca para elegir ubicación', style: TextStyle(color: Colors.white, fontSize: 18)),
        backgroundColor: const Color(0xFF1A1A1A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
          : FlutterMap(
        options: MapOptions(
          initialCenter: _initialLocation,
          initialZoom: 16.0,
          onTap: (tapPosition, point) {
            setState(() => _selectedLocation = point);
          },
        ),
        children: [
          // 1. Satélite
          TileLayer(
            urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
            userAgentPackageName: 'com.example.geomemo',
          ),
          // 2. Nombres y Calles Híbridas
          TileLayer(
            urlTemplate: 'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
            userAgentPackageName: 'com.example.geomemo',
          ),
          if (_selectedLocation != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: _selectedLocation!,
                  width: 50,
                  height: 50,
                  child: const Icon(Icons.location_on, color: Colors.redAccent, size: 45),
                ),
              ],
            ),
        ],
      ),
      floatingActionButton: _selectedLocation == null
          ? null
          : FloatingActionButton.extended(
        backgroundColor: Colors.tealAccent,
        onPressed: () {
          Navigator.pop(context, _selectedLocation);
        },
        label: const Text('Confirmar lugar', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.check, color: Colors.black),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}