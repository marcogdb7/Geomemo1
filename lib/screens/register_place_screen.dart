import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../models/place.dart';
import '../services/place_service.dart';
import '../services/location_service.dart';
import '../services/cloudinary_service.dart'; // IMPORTANTE: Importamos tu servicio de fotos
import 'map_picker_screen.dart';

class RegisterPlaceScreen extends StatefulWidget {
  const RegisterPlaceScreen({super.key});

  @override
  State<RegisterPlaceScreen> createState() => _RegisterPlaceScreenState();
}

class _RegisterPlaceScreenState extends State<RegisterPlaceScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final PlaceService _placeService = PlaceService();
  final LocationService _locationService = LocationService();

  final ImagePicker _picker = ImagePicker();
  File? _imageFile;

  String? _selectedCategory;
  LatLng? _customLocation;
  bool _isSaving = false;

  final List<String> _categories = [
    'Restaurantes',
    'Turismo',
    'Entretenimiento',
    'Compras',
    'Hospedaje',
    'Cafeterias',
    'Otros',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _obtenerImagen(ImageSource source) async {
    try {
      final XFile? foto = await _picker.pickImage(source: source, imageQuality: 80);
      if (foto != null) {
        setState(() => _imageFile = File(foto.path));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al acceder al almacenamiento o cámara')),
      );
    }
  }

  void _mostrarOpcionesImagen() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2A2A2A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Seleccionar foto del lugar', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              const Divider(color: Colors.white12, height: 1),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.tealAccent),
                title: const Text('Tomar foto con la cámara', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _obtenerImagen(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.tealAccent),
                title: const Text('Elegir de la galería', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _obtenerImagen(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveLugar() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingresa el nombre del lugar')));
      return;
    }
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona una categoría')));
      return;
    }

    setState(() => _isSaving = true);

    // 1. SUBIR LA FOTO A LA NUBE
    String urlImagenSubida = ''; // Por defecto va vacío
    if (_imageFile != null) {
      try {
        // Asegúrate de que el método en tu cloudinary_service se llame uploadImage
        final String? url = await CloudinaryService().uploadImage(_imageFile!);
        if (url != null) {
          urlImagenSubida = url;
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al subir la foto a la nube')));
        setState(() => _isSaving = false);
        return;
      }
    }

    // 2. OBTENER COORDENADAS
    double lat;
    double lng;
    if (_customLocation != null) {
      lat = _customLocation!.latitude;
      lng = _customLocation!.longitude;
    } else {
      final position = await _locationService.getCurrentLocation();
      if (position == null) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo obtener ubicación. Usa el mapa para elegirla.')));
        return;
      }
      lat = position.latitude;
      lng = position.longitude;
    }

    // 3. CREAR EL OBJETO LUGAR CON LA IMAGEN INCLUIDA
    final newPlace = Place(
      id: '',
      name: _nameController.text.trim(),
      category: _selectedCategory!,
      ratingSum: 0,
      ratingCount: 0,
      distanceKm: 0,
      description: _descriptionController.text.trim(),
      latitude: lat,
      longitude: lng,
      imageUrl: urlImagenSubida, // Guardamos el link de la foto aquí
    );

    // 4. GUARDAR EN FIREBASE
    try {
      await _placeService.addPlace(newPlace).timeout(
        const Duration(seconds: 5),
        onTimeout: () => throw Exception('Timeout'),
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lugar registrado correctamente')));
    } catch (e) {
      if (!mounted) return;
      if (e.toString().contains('Timeout')) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Guardado localmente. Se subirá luego.')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: const Text('Nuevo Lugar', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: 'Ingrese Nombre...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: 'Descripción...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),

            const Text('Categorías', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.tealAccent : const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(cat, style: TextStyle(color: isSelected ? Colors.black : Colors.white70, fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            const Text('Foto del lugar', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _mostrarOpcionesImagen,
              child: Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white24)),
                child: _imageFile != null
                    ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(_imageFile!, fit: BoxFit.cover))
                    : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo, color: Colors.white54, size: 40),
                    SizedBox(height: 12),
                    Text('Toca para agregar una foto', style: TextStyle(color: Colors.white54, fontSize: 14)),
                    SizedBox(height: 4),
                    Text('Cámara o Galería', style: TextStyle(color: Colors.tealAccent, fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // --- CONTROLES DE UBICACIÓN ---
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  Icon(Icons.my_location, color: _customLocation != null ? Colors.tealAccent : Colors.white54, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _customLocation != null ? 'Ubicación seleccionada en mapa' : 'Usando ubicación actual',
                          style: TextStyle(color: _customLocation != null ? Colors.tealAccent : Colors.white, fontWeight: FontWeight.w500),
                        ),
                        if (_customLocation == null)
                          const Text('Se usará tu GPS por defecto.', style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      // Abre la pantalla del mapa y espera a que devuelva la coordenada elegida
                      final LatLng? picked = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const MapPickerScreen()),
                      );
                      if (picked != null) {
                        setState(() => _customLocation = picked);
                      }
                    },
                    child: const Text('Cambiar', style: TextStyle(color: Colors.tealAccent)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveLugar,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: _isSaving
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                    : const Text('Registrar Lugar', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}