import 'package:flutter/material.dart';
import '../services/user_service.dart';

class SettingsScreen extends StatefulWidget {
  final String currentUnit; // 'km' o 'mi'
  final String currentThemeMode; // 'dark' o 'light'
  const SettingsScreen({
    super.key,
    required this.currentUnit,
    required this.currentThemeMode,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final UserService _userService = UserService();
  late String _selectedUnit;
  late String _selectedTheme;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedUnit = widget.currentUnit;
    _selectedTheme = widget.currentThemeMode;
  }

  Future<void> _changeUnit(String unit) async {
    if (unit == _selectedUnit) return;
    final previous = _selectedUnit;
    setState(() {
      _selectedUnit = unit;
      _isSaving = true;
    });
    try {
      await _userService.updateDistanceUnit(unit);
    } catch (e) {
      if (!mounted) return;
      setState(() => _selectedUnit = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _changeTheme(String mode) async {
    if (mode == _selectedTheme) return;
    final previous = _selectedTheme;
    setState(() {
      _selectedTheme = mode;
      _isSaving = true;
    });
    try {
      await _userService.updateThemeMode(mode);
    } catch (e) {
      if (!mounted) return;
      setState(() => _selectedTheme = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _optionTile({
    required bool isSelected,
    required VoidCallback onTap,
    required String label,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: _isSaving ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.tealAccent.withOpacity(0.15) : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.tealAccent : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.tealAccent : Colors.white54, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.tealAccent : Colors.white70,
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: Colors.tealAccent, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: const Text('Configuración', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Unidad de distancia', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 10),
            _optionTile(
              isSelected: _selectedUnit == 'km',
              onTap: () => _changeUnit('km'),
              label: 'Kilómetros (km)',
              icon: Icons.straighten,
            ),
            const SizedBox(height: 10),
            _optionTile(
              isSelected: _selectedUnit == 'mi',
              onTap: () => _changeUnit('mi'),
              label: 'Millas (mi)',
              icon: Icons.route,
            ),

            const SizedBox(height: 28),
            const Text('Apariencia', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 10),
            _optionTile(
              isSelected: _selectedTheme == 'dark',
              onTap: () => _changeTheme('dark'),
              label: 'Modo oscuro',
              icon: Icons.dark_mode_outlined,
            ),
            const SizedBox(height: 10),
            _optionTile(
              isSelected: _selectedTheme == 'light',
              onTap: () => _changeTheme('light'),
              label: 'Modo claro',
              icon: Icons.light_mode_outlined,
            ),
          ],
        ),
      ),
    );
  }
}