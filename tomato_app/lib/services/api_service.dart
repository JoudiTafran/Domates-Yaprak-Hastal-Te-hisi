import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prediction_result.dart';

class ApiService {
  static const String _defaultBaseUrl = 'http://10.0.2.2:8000'; // Android emulator → localhost
  static const String _prefKeyUrl = 'backend_url';

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefKeyUrl) ?? _defaultBaseUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKeyUrl, url);
  }

  /// Analyze a tomato leaf image via the backend API.
  /// Returns [PredictionResult] on success, throws on error.
  static Future<PredictionResult> analyze(File imageFile) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl/predict');

    final request = http.MultipartRequest('POST', uri);
    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    try {
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return PredictionResult.fromJson(json);
      } else {
        throw ApiException(
          'Server returned ${response.statusCode}: ${response.body}',
        );
      }
    } on SocketException {
      throw ApiException(
        'Cannot connect to backend. Make sure the server is running at $baseUrl',
      );
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    }
  }

  /// Health check
  static Future<bool> ping() async {
    final baseUrl = await getBaseUrl();
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
