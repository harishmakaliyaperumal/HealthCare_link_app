// lib/services/api_service.dart
import 'dart:convert';
import 'package:healthcare_app/features/core/constants/sharedpreferencesservice.dart';
import 'package:http/http.dart' as http;


class ApiService {
  static const String baseUrl = 'http://13.127.182.118:8080';

  final SharedPreferencesService _prefsService;

  ApiService(this._prefsService);

  // Get headers with authentication if available
  Map<String, String> get _headers {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
    };

    final jwt = _prefsService.getJwt();
    if (jwt != null && jwt.isNotEmpty) {
      headers['Authorization'] = 'Bearer $jwt';
    }

    return headers;
  }

  // Generic GET request
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: _headers,
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to make GET request: $e');
    }
  }

  // Generic POST request
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: _headers,
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to make POST request: $e');
    }
  }

  // Generic PUT request
  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: _headers,
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to make PUT request: $e');
    }
  }

  // Generic DELETE request
  Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: _headers,
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to make DELETE request: $e');
    }
  }

  // Handle API response
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else if (response.statusCode == 401) {
      throw Exception("Unauthorized: Invalid credentials");
    } else if (response.statusCode == 403) {
      throw Exception("Forbidden: Access denied");
    } else if (response.statusCode >= 400 && response.statusCode < 500) {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Client error occurred');
    } else if (response.statusCode >= 500) {
      throw Exception("Server error: Please try again later");
    } else {
      throw Exception("Unexpected error occurred");
    }
  }
}