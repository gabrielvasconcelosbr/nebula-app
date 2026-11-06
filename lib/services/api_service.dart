import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quiz_models.dart';
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = 'https://sua-api.com/api';
  static const Duration _timeout = Duration(seconds: 15);

  static Future<Map<String, String>> _headers({bool forceRefresh = false}) async {
    final token = await AuthService.getIdToken(forceRefresh: forceRefresh);

    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> _send(
    Future<http.Response> Function(Map<String, String> headers) request,
  ) async {
    var response = await request(await _headers()).timeout(_timeout);

    if (response.statusCode == 401) {
      response = await request(await _headers(forceRefresh: true)).timeout(_timeout);
    }

    return response;
  }

  static Future<Map<String, dynamic>> submitQuizResult(
    QuizScoreTracker scoreTracker,
  ) async {
    final response = await _send(
      (headers) => http.post(
        Uri.parse('$baseUrl/quiz/submit'),
        headers: headers,
        body: jsonEncode(scoreTracker.toJson()),
      ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Falha ao enviar respostas do quiz: ${response.statusCode}');
  }

  static Future<Map<String, dynamic>> getPersonalizedContent() async {
    final response = await _send(
      (headers) => http.get(
        Uri.parse('$baseUrl/user/recommendations'),
        headers: headers,
      ),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Falha ao buscar conteúdo personalizado: ${response.statusCode}');
  }
}