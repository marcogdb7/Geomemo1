import 'package:flutter/material.dart';
import 'home_screen.dart';
import '../services/user_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentStep = 0;
  bool _isSaving = false;

  final UserService _userService = UserService();

  // Paso 1
  final List<Map<String, dynamic>> _categories = [
    {'label': 'Restaurantes', 'icon': Icons.restaurant, 'selected': false},
    {'label': 'Cafeterías', 'icon': Icons.local_cafe, 'selected': false},
    {'label': 'Turismo', 'icon': Icons.location_city, 'selected': false},
    {'label': 'Compras', 'icon': Icons.shopping_bag, 'selected': false},
    {'label': 'Entretenimiento', 'icon': Icons.theater_comedy, 'selected': false},
    {'label': 'Hospedaje', 'icon': Icons.hotel, 'selected': false},
  ];
  double _maxDistance = 5;

  // Paso 2
  String? _selectedGroup;
  final List<Map<String, dynamic>> _groupOptions = [
    {'label': 'Solo', 'icon': Icons.person},
    {'label': 'En pareja', 'icon': Icons.favorite},
    {'label': 'Con amigos', 'icon': Icons.group},
    {'label': 'En familia', 'icon': Icons.family_restroom},
  ];

  // Paso 3
  String? _selectedFrequency;
  final List<String> _frequencyOptions = [
    'Casi todos los días',
    'Una vez a la semana',
    'Una o dos veces al mes',
    'Ocasionalmente',
  ];

  Future<void> _nextStep() async {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      setState(() => _isSaving = true);

      final selectedCategories = _categories
          .where((c) => c['selected'] == true)
          .map((c) => c['label'] as String)
          .toList();

      try {
        await _userService.savePreferences(
          favoriteCategories: selectedCategories,
          maxDistance: _maxDistance,
          groupPreference: _selectedGroup ?? '',
          visitFrequency: _selectedFrequency ?? '',
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('No se pudieron guardar tus preferencias: $e')),
          );
        }
      }

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
      );
    }
  }

  bool _canContinue() {
    if (_currentStep == 0) {
      return _categories.any((c) => c['selected'] == true);
    } else if (_currentStep == 1) {
      return _selectedGroup != null;
    } else {
      return _selectedFrequency != null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Barra de progreso
              Row(
                children: [
                  ...List.generate(3, (index) => Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(right: index < 2 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: index <= _currentStep
                            ? Colors.tealAccent
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  )),
                  const SizedBox(width: 12),
                  Text(
                    'Paso ${_currentStep + 1} de 3',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Contenido del paso actual
              Expanded(
                child: SingleChildScrollView(
                  child: _buildCurrentStep(),
                ),
              ),

              const SizedBox(height: 16),

              // Botón siguiente / finalizar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_canContinue() && !_isSaving) ? _nextStep : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.tealAccent,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: Colors.white12,
                    disabledForegroundColor: Colors.white38,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
                      : Text(
                    _currentStep < 2 ? 'Siguiente' : 'Comenzar',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      default:
        return _buildStep3();
    }
  }

  // Paso 1: categorías + distancia
  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '¿Qué tipos de lugares te gustan?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Selecciona una o más categorías. Puedes cambiarlas después.',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 2.8,
          children: _categories.map((cat) {
            final isSelected = cat['selected'] as bool;
            return GestureDetector(
              onTap: () {
                setState(() {
                  cat['selected'] = !isSelected;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.tealAccent.withOpacity(0.15)
                      : const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? Colors.tealAccent : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(
                      cat['icon'] as IconData,
                      color: isSelected ? Colors.tealAccent : Colors.white54,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cat['label'] as String,
                        style: TextStyle(
                          color: isSelected ? Colors.tealAccent : Colors.white70,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        const Text(
          'Distancia máxima',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: Colors.tealAccent,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: Colors.tealAccent,
                  overlayColor: Colors.tealAccent.withOpacity(0.2),
                ),
                child: Slider(
                  value: _maxDistance,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  onChanged: (value) {
                    setState(() => _maxDistance = value);
                  },
                ),
              ),
            ),
            Text(
              '${_maxDistance.toInt()} km',
              style: const TextStyle(
                color: Colors.tealAccent,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Paso 2: con quién sales
  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '¿Cómo sueles salir?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Esto nos ayuda a recomendarte lugares con el ambiente adecuado.',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 24),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.6,
          children: _groupOptions.map((option) {
            final isSelected = _selectedGroup == option['label'];
            return GestureDetector(
              onTap: () {
                setState(() => _selectedGroup = option['label'] as String);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.tealAccent.withOpacity(0.15)
                      : const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? Colors.tealAccent : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      option['icon'] as IconData,
                      color: isSelected ? Colors.tealAccent : Colors.white54,
                      size: 28,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      option['label'] as String,
                      style: TextStyle(
                        color: isSelected ? Colors.tealAccent : Colors.white70,
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // Paso 3: frecuencia
  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '¿Con qué frecuencia visitas lugares nuevos?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Así sabremos cada cuánto mostrarte nuevas recomendaciones.',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 24),
        ..._frequencyOptions.map((option) {
          final isSelected = _selectedFrequency == option;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedFrequency = option);
            },
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.tealAccent.withOpacity(0.15)
                    : const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? Colors.tealAccent : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      option,
                      style: TextStyle(
                        color: isSelected ? Colors.tealAccent : Colors.white70,
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle,
                        color: Colors.tealAccent, size: 20),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}