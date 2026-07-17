import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../models/place.dart';
import '../models/app_user.dart';
import '../services/place_service.dart';
import '../services/favorite_service.dart';
import '../services/user_service.dart';
import '../utils/distance_utils.dart';
import 'register_visit_screen.dart';

class PlaceDetailScreen extends StatefulWidget {
  final Place place;

  const PlaceDetailScreen({super.key, required this.place});

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen>
    with SingleTickerProviderStateMixin {
  final FavoriteService _favoriteService = FavoriteService();
  bool _isTogglingFavorite = false;
  late Place _place;

  late AnimationController _likeAnimController;
  late Animation<double> _likeScaleAnim;

  @override
  void initState() {
    super.initState();
    _place = widget.place;

    _likeAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _likeScaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _likeAnimController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _likeAnimController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(bool isCurrentlyFavorite) async {
    setState(() => _isTogglingFavorite = true);

    // Solo animamos el "pop" cuando se está agregando a favoritos, no al quitar.
    if (!isCurrentlyFavorite) {
      _likeAnimController.forward(from: 0);
    }

    try {
      await _favoriteService.toggleFavorite(_place, !isCurrentlyFavorite);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al actualizar favoritos')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isTogglingFavorite = false);
      }
    }
  }

  Future<void> _sharePlace() async {
    final buffer = StringBuffer()
      ..writeln('¡Mira este lugar en GeoMemo! 📍')
      ..writeln(_place.name)
      ..writeln(_place.category);

    if (_place.description.isNotEmpty) {
      buffer.writeln(_place.description);
    }

    if (_place.latitude != 0 || _place.longitude != 0) {
      buffer.writeln(
        'https://www.google.com/maps/search/?api=1&query=${_place.latitude},${_place.longitude}',
      );
    }

    await Share.share(buffer.toString(), subject: _place.name);
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap, Color iconColor = Colors.white}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: Colors.black54,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Verificamos si el lugar tiene una imagen guardada que no sea el texto vacío ''
    final bool hasImage = _place.imageUrl.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: Column(
        children: [
          // HEADER: Imagen de portada y botones flotantes
          Stack(
            children: [
              Container(
                height: 250,
                width: double.infinity,
                color: const Color(0xFF2A2A2A),
                child: hasImage
                    ? Image.network(
                  _place.imageUrl, // SIN el signo de exclamación (!)
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(Icons.broken_image, size: 80, color: Colors.white24),
                  ),
                )
                    : const Center(
                  child: Icon(Icons.image, size: 80, color: Colors.white24),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _circleButton(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.pop(context),
                      ),
                      Row(
                        children: [
                          // Botón Compartir
                          _circleButton(
                            icon: Icons.share_outlined,
                            onTap: _sharePlace,
                          ),
                          const SizedBox(width: 10),

                          // Botón Eliminar
                          _circleButton(
                            icon: Icons.delete_outline,
                            iconColor: Colors.redAccent,
                            onTap: () async {
                              final confirmar = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: const Color(0xFF2A2A2A),
                                  title: const Text('¿Eliminar lugar?', style: TextStyle(color: Colors.white)),
                                  content: const Text('Esta acción eliminará el lugar de la comunidad.', style: TextStyle(color: Colors.white70)),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar', style: TextStyle(color: Colors.white54))),
                                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent))),
                                  ],
                                ),
                              );

                              if (confirmar == true) {
                                try {
                                  await PlaceService().deletePlace(_place.id);
                                  if (!context.mounted) return;
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lugar eliminado con éxito')));
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al intentar eliminar')));
                                }
                              }
                            },
                          ),
                          const SizedBox(width: 10),

                          // Botón Favorito (con animación de "pop")
                          StreamBuilder<bool>(
                            stream: _favoriteService.isFavorite(_place.id),
                            builder: (context, snapshot) {
                              final isFav = snapshot.data ?? false;
                              return GestureDetector(
                                onTap: _isTogglingFavorite ? null : () => _toggleFavorite(isFav),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: _isTogglingFavorite
                                      ? const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                      : ScaleTransition(
                                    scale: _likeScaleAnim,
                                    child: Icon(
                                      isFav ? Icons.favorite : Icons.favorite_border,
                                      color: isFav ? Colors.redAccent : Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // CUERPO: Información del Lugar
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _place.name,
                            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _place.category,
                            style: const TextStyle(color: Colors.white54, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            _place.ratingCount == 0
                                ? '0.0'
                                : (_place.ratingSum / _place.ratingCount).toStringAsFixed(1),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.white54, size: 16),
                    const SizedBox(width: 8),
                    StreamBuilder<AppUser?>(
                      stream: UserService().watchCurrentUser(),
                      builder: (context, snap) {
                        final unit = snap.data?.distanceUnit ?? 'km';
                        return Text(
                          '${DistanceUtils.format(_place.distanceKm, unit)} de tu ubicación',
                          style: const TextStyle(color: Colors.white54, fontSize: 14),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // BOTONES DE ACCIÓN
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2A2A2A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.directions, color: Colors.tealAccent),
                        onPressed: () async {
                          final Uri googleMapsUrl = Uri.parse(
                              'https://www.google.com/maps/dir/?api=1&destination=${_place.latitude},${_place.longitude}'
                          );
                          try {
                            await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('No se pudo abrir Google Maps')),
                            );
                          }
                        },
                        label: const Text('Ver ruta'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.tealAccent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.edit_note, color: Colors.black),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => RegisterVisitScreen(place: _place)),
                          );
                        },
                        label: const Text('Registrar visita', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}