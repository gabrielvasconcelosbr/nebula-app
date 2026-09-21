import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quiz_models.dart';

class ApiService {
  static const String baseUrl = 'https://sua-api.com/api';

  static Future<Map<String, dynamic>> submitQuizResult({
    required String userToken,
    required QuizScoreTracker scoreTracker,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/quiz/submit'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $userToken',
      },
      body: jsonEncode(scoreTracker.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Falha ao enviar respostas do quiz: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> getPersonalizedContent({
    required String userToken,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/user/recommendations'),
      headers: {'Authorization': 'Bearer $userToken'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Falha ao buscar conteúdo personalizado: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Falha no login: ${response.statusCode}');
    }
  }
}