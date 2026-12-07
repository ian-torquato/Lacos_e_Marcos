import 'dart:convert';
import 'package:http/http.dart' as http;

class BabiesApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  listarBebes() async {
    final response = await http.get(Uri.parse('$baseUrl/babies'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Falha ao carregar bebês (${response.statusCode})');
  }

  buscarBebePorId(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/babies/$id'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Falha ao carregar bebê (${response.statusCode})');
  }
  listarMarcos({String? babyId}) async {
    final endpoint = (babyId != null && babyId.isNotEmpty)
        ? '$baseUrl/babies/$babyId/milestones'
        : '$baseUrl/milestones';
    final response = await http.get(Uri.parse(endpoint));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Falha ao carregar marcos (${response.statusCode})');
  }
  registrarMarco({
    required String babyId,
    required Map<String, dynamic> dados,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/babies/$babyId/milestones'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(dados),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    throw Exception('Falha ao registrar marco (${response.statusCode})');
  }
}