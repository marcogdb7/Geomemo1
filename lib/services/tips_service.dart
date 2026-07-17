import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tip.dart';

class TipsService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  // 1. GET: Leer todos los tips
  Future<List<Tip>> getTips() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Tip.fromJson(data)).toList();
    } else {
      throw Exception('Error al cargar los tips');
    }
  }

  // 2. POST: Crear un nuevo tip
  Future<Tip> createTip(Tip tip) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      body: json.encode(tip.toJson()),
      headers: {'Content-type': 'application/json; charset=UTF-8'},
    );
    if (response.statusCode == 201) {
      return Tip.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al crear el tip');
    }
  }

  // 3. PUT: Actualizar un tip existente
  Future<Tip> updateTip(int id, Tip tip) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      body: json.encode(tip.toJson()),
      headers: {'Content-type': 'application/json; charset=UTF-8'},
    );
    if (response.statusCode == 200) {
      return Tip.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al actualizar el tip');
    }
  }

  // 4. DELETE: Eliminar un tip
  Future<void> deleteTip(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Error al eliminar el tip');
    }
  }
}