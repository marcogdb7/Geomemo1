import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'community_tips_screen.dart'; // <-- Aquí importamos la nueva pantalla API
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import '../models/app_user.dart';
import '../models/visit.dart';
import '../services/user_service.dart';
import '../services/visit_service.dart';
import '../services/favorite_service.dart';
import '../services/auth_service.dart';
import '../utils/distance_utils.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  final VisitService _visitService = VisitService();
  final FavoriteService _favoriteService = FavoriteService();
  final AuthService _authService = AuthService();

  int _visitedCount = 0;
  int _favoritesCount = 0;
  double _averageRating = 0;
  String _mostVisitedCategory = '—';
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final visits = await _visitService.getMyVisitsOnce();
    final favoritesCount = await _favoriteService.getMyFavoritesCount();
    double avgRating = 0;
    String mostVisitedCategory = '—';

    if (visits.isNotEmpty) {
      final totalRating = visits.fold<double>(0, (sum, v) => sum + v.rating);
      avgRating = totalRating / visits.length;

      final categoryCounts = <String, int>{};
      for (final visit in visits) {
        categoryCounts[visit.placeCategory] =
            (categoryCounts[visit.placeCategory] ?? 0) + 1;
      }
      mostVisitedCategory = categoryCounts.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
    }

    if (!mounted) return;
    setState(() {
      _visitedCount = visits.length;
      _favoritesCount = favoritesCount;
      _averageRating = avgRating;
      _mostVisitedCategory = mostVisitedCategory;
      _isLoadingStats = false;
    });
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<AppUser?>(
        stream: _userService.watchCurrentUser(),
        builder: (context, snapshot) {
          final firebaseEmail = FirebaseAuth.instance.currentUser?.email ?? '';
          final username = snapshot.data?.username ?? 'Usuario';
          final email = snapshot.data?.email ?? firebaseEmail;
          final favoriteCategories = snapshot.data?.favoriteCategories ?? [];
          final maxDistance = snapshot.data?.maxDistance;
          final groupPreference = snapshot.data?.groupPreference ?? '';
          final visitFrequency = snapshot.data?.visitFrequency ?? '';
          final photoUrl = snapshot.data?.photoUrl ?? '';
          final distanceUnit = snapshot.data?.distanceUnit ?? 'km';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Avatar e info del usuario
                Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.tealAccent.withOpacity(0.2),
                        shape: BoxShape.circle,
                        image: photoUrl.isNotEmpty
                            ? DecorationImage(
                          image: NetworkImage(photoUrl),
                          fit: BoxFit.cover,
                        )
                            : null,
                      ),
                      child: photoUrl.isEmpty
                          ? Center(
                        child: Text(
                          _getInitials(username),
                          style: const TextStyle(
                            color: Colors.tealAccent,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: const TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Estadísticas (calculadas de tu actividad real)
                _isLoadingStats
                    ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: CircularProgressIndicator(color: Colors.tealAccent),
                )
                    : GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.8,
                  children: [
                    _StatCard(value: '$_visitedCount', label: 'Lugares visitados'),
                    _StatCard(value: '$_favoritesCount', label: 'Favoritos'),
                    _StatCard(
                      value: _averageRating.toStringAsFixed(1),
                      label: 'Calificación promedio',
                    ),
                    _StatCard(
                      value: _mostVisitedCategory,
                      label: 'Categoría más visitada',
                      smallValue: true,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Preferencias del onboarding (lo que el usuario eligió al registrarse)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.tune, color: Colors.tealAccent, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Tus preferencias',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      const Text(
                        'Categorías favoritas',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      favoriteCategories.isEmpty
                          ? const Text(
                        'No definidas',
                        style: TextStyle(color: Colors.white38, fontSize: 13),
                      )
                          : Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: favoriteCategories.map((cat) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.tealAccent.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              cat,
                              style: const TextStyle(
                                color: Colors.tealAccent,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Distancia máxima',
                            style: TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                          Text(
                            maxDistance != null
                                ? DistanceUtils.format(maxDistance, distanceUnit)
                                : '—',
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Suele salir',
                            style: TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                          Text(
                            groupPreference.isEmpty ? '—' : groupPreference,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Frecuencia de visitas',
                            style: TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                          Flexible(
                            child: Text(
                              visitFrequency.isEmpty ? '—' : visitFrequency,
                              textAlign: TextAlign.end,
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Opciones
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _ProfileOption(
                        icon: Icons.person_outline,
                        label: 'Editar perfil',
                        onTap: () {
                          final currentUser = snapshot.data ??
                              AppUser(
                                uid: FirebaseAuth.instance.currentUser?.uid ?? '',
                                username: username,
                                email: email,
                              );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditProfileScreen(currentUser: currentUser),
                            ),
                          );
                        },
                        showDivider: true,
                      ),
                      _ProfileOption(
                        icon: Icons.settings_outlined,
                        label: 'Configuración',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SettingsScreen(
                                currentUnit: distanceUnit,
                                currentThemeMode: snapshot.data?.themeMode ?? 'dark',
                              ),
                            ),
                          );
                        },
                        showDivider: true,
                      ),
                      // <-- AQUÍ ESTÁ EL BOTÓN DE TU API -->
                      _ProfileOption(
                        icon: Icons.forum_outlined,
                        label: 'Tips de la Comunidad',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const CommunityTipsScreen()),
                          );
                        },
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Cerrar sesión
                GestureDetector(
                  onTap: () => _confirmLogout(context),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.logout, color: Colors.redAccent, size: 20),
                        SizedBox(width: 12),
                        Text(
                          'Cerrar sesión',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          '¿Cerrar sesión?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Tendrás que volver a iniciar sesión para acceder a tu cuenta.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _authService.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
              );
            },
            child: const Text('Cerrar sesión',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final bool smallValue;

  const _StatCard({
    required this.value,
    required this.label,
    this.smallValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10), // Ajusté el padding para dar más espacio
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // <-- AQUÍ ESTÁ LA MAGIA PARA QUITAR LAS LETRAS ROJAS (FittedBox) -->
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontSize: smallValue ? 15 : 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showDivider;

  const _ProfileOption({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: Colors.white70, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white38, size: 18),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(height: 1, color: Colors.white12, indent: 16),
      ],
    );
  }
}