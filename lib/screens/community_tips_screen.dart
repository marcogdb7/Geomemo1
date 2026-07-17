import 'package:flutter/material.dart';
import '../models/tip.dart';
import '../services/tips_service.dart';

class CommunityTipsScreen extends StatefulWidget {
  const CommunityTipsScreen({super.key});

  @override
  State<CommunityTipsScreen> createState() => _CommunityTipsScreenState();
}

class _CommunityTipsScreenState extends State<CommunityTipsScreen> {
  final TipsService _tipsService = TipsService();
  List<Tip> _tips = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTips();
  }

  Future<void> _loadTips() async {
    setState(() => _isLoading = true);
    try {
      // Timeout también en la lectura
      final tips = await _tipsService.getTips().timeout(const Duration(seconds: 5));
      if (!mounted) return;
      setState(() {
        _tips = tips.take(15).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _mostrarMensaje('Error al cargar tips. Revisa tu conexión.');
    }
  }

  void _mostrarMensaje(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  void _mostrarDialogoTip([Tip? tip]) {
    final titleController = TextEditingController(text: tip?.title ?? '');
    final bodyController = TextEditingController(text: tip?.body ?? '');

    showDialog(
      context: context,
      barrierDismissible: false, // Evita cerrar el diálogo tocando afuera accidentalmente
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: Text(tip == null ? 'Compartir un Tip' : 'Editar Tip', style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(hintText: 'Título del tip', hintStyle: TextStyle(color: Colors.white54)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: bodyController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(hintText: 'Descripción o consejo...', hintStyle: TextStyle(color: Colors.white54)),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent, foregroundColor: Colors.black),
            onPressed: () async {
              // Validamos que no envíen espacios vacíos
              if (titleController.text.trim().isEmpty || bodyController.text.trim().isEmpty) {
                _mostrarMensaje('Por favor, completa todos los campos.');
                return;
              }

              Navigator.pop(context);
              setState(() => _isLoading = true);

              final nuevoTip = Tip(id: tip?.id, title: titleController.text.trim(), body: bodyController.text.trim());

              try {
                if (tip == null) {
                  final creado = await _tipsService.createTip(nuevoTip).timeout(const Duration(seconds: 5));
                  setState(() => _tips.insert(0, creado));
                  _mostrarMensaje('Tip compartido (POST exitoso)');
                } else {
                  final actualizado = await _tipsService.updateTip(tip.id!, nuevoTip).timeout(const Duration(seconds: 5));
                  final index = _tips.indexWhere((t) => t.id == tip.id);
                  setState(() => _tips[index] = actualizado);
                  _mostrarMensaje('Tip actualizado (PUT exitoso)');
                }
              } catch (e) {
                _mostrarMensaje('Sin conexión o servidor muy lento. Intenta de nuevo.');
              } finally {
                if (mounted) setState(() => _isLoading = false);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _eliminarTip(int id) async {
    setState(() => _isLoading = true);
    try {
      await _tipsService.deleteTip(id).timeout(const Duration(seconds: 5));
      setState(() => _tips.removeWhere((t) => t.id == id));
      _mostrarMensaje('Tip eliminado (DELETE exitoso)');
    } catch (e) {
      _mostrarMensaje('Error de conexión al intentar eliminar.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        title: const Text('Tips de la Comunidad', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1A1A1A),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTips,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.tealAccent,
        onPressed: () => _mostrarDialogoTip(),
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
          : _tips.isEmpty
          ? const Center(child: Text("No hay tips disponibles.", style: TextStyle(color: Colors.white54)))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tips.length,
        itemBuilder: (context, index) {
          final tip = _tips[index];
          return Card(
            color: const Color(0xFF2A2A2A),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(tip.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text(tip.body, style: const TextStyle(color: Colors.white70)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white54),
                    onPressed: () => _mostrarDialogoTip(tip),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => _eliminarTip(tip.id!),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}