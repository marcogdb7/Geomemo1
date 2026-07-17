import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/place.dart';
import '../models/visit.dart';
import '../services/visit_service.dart';
import '../services/place_service.dart';

class RegisterVisitScreen extends StatefulWidget {
  final Place place;

  const RegisterVisitScreen({super.key, required this.place});

  @override
  State<RegisterVisitScreen> createState() => _RegisterVisitScreenState();
}

class _RegisterVisitScreenState extends State<RegisterVisitScreen> {
  DateTime _selectedDate = DateTime.now();
  double _rating = 0;
  final TextEditingController _reviewController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final VisitService _visitService = VisitService();
  final PlaceService _placeService = PlaceService();
  bool _isSaving = false;

  @override
  void dispose() {
    _reviewController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveVisit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una calificación antes de guardar')),
      );
      return;
    }

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay sesión activa. Inicia sesión de nuevo.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final visit = Visit(
        id: '',
        placeId: widget.place.id,
        placeName: widget.place.name,
        placeCategory: widget.place.category,
        userId: userId,
        visitDate: _selectedDate,
        rating: _rating,
        review: _reviewController.text.trim(),
        personalNotes: _notesController.text.trim(),
      );

      // Guarda la visita en Firestore (Con límite de 5 segundos)
      await _visitService.addVisit(visit).timeout(
        const Duration(seconds: 5),
        onTimeout: () => throw Exception('Timeout'),
      );

      // Actualiza la calificación promedio del lugar (Con límite de 5 segundos)
      await _placeService.addRatingToPlace(widget.place.id, _rating).timeout(
        const Duration(seconds: 5),
        onTimeout: () => throw Exception('Timeout'),
      );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visita registrada correctamente')),
      );
    } catch (e) {
      if (!mounted) return;

      // Si fue por mala conexión, cerramos la pantalla y avisamos
      if (e.toString().contains('Timeout')) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visita guardada localmente. Se subirá al recuperar conexión.')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String _formatDate(DateTime date) {
    const meses = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    return '${date.day} de ${meses[date.month - 1]}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: const Text('Registrar visita', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.place, color: Colors.white54),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.place.name,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        widget.place.category,
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text('Fecha de visita', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.black54),
                    const SizedBox(width: 8),
                    Text(_formatDate(_selectedDate), style: const TextStyle(color: Colors.black87)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            const Text('Calificación', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              children: [
                ...List.generate(5, (index) {
                  final starPosition = index + 1;
                  IconData starIcon;
                  if (_rating >= starPosition) {
                    starIcon = Icons.star;
                  } else if (_rating >= starPosition - 0.5) {
                    starIcon = Icons.star_half;
                  } else {
                    starIcon = Icons.star_border;
                  }
                  return Icon(starIcon, color: Colors.amber, size: 30);
                }),
                const SizedBox(width: 10),
                Text(
                  _rating.toStringAsFixed(1),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ],
            ),
            Slider(
              value: _rating,
              min: 0,
              max: 5,
              divisions: 10,
              activeColor: Colors.tealAccent,
              inactiveColor: Colors.white24,
              onChanged: (value) {
                setState(() {
                  _rating = value;
                });
              },
            ),
            const SizedBox(height: 10),

            const Text('Reseña', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: _reviewController,
              maxLines: 3,
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Cuéntanos qué te pareció el lugar...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 18),

            const Text('Notas personales', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: _notesController,
              maxLines: 2,
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Ej: Pedir el ramen picante la próxima vez',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveVisit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black,
                  ),
                )
                    : const Text('Guardar visita',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}