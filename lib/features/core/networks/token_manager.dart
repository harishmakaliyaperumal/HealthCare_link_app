import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TokenManager {
  // Keys for SharedPreferences
  static const String JWT_KEY = 'jwt';
  static const String REFRESH_TOKEN_KEY = 'refreshToken';

  // Get the current access token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(JWT_KEY);
  }

  // Save both tokens
  Future<void> saveTokens({required String jwt, required String refreshToken}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(JWT_KEY, jwt);
    await prefs.setString(REFRESH_TOKEN_KEY, refreshToken);
  }

  // Get the refresh token
  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(REFRESH_TOKEN_KEY);
  }

  // Refresh token and get new access token
  Future<String?> refreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = await getRefreshToken();

    if (refreshToken == null) {
      print("No refresh token available");
      return null;
    }

    try {
      final dio = Dio();
      final response = await dio.post(
        'http://35.154.204.85/auth/refresh-token', // Use consistent base URL
        options: Options(headers: {
          'Authorization': 'Bearer $refreshToken',
        }),
      );

      if (response.statusCode == 200) {
        if (response.data['jwt'] != null) {
          final newJwt = response.data['jwt'];
          // Store the new JWT token
          await prefs.setString(JWT_KEY, newJwt);
          print("✅ Token refreshed successfully");
          return newJwt;
        } else {
          print("❌ JWT not found in refresh response");
        }
      } else {
        print("❌ Refresh token request failed with status: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Token refresh failed: $e");
      // Clear tokens if refresh fails - user needs to login again
      await prefs.remove(JWT_KEY);
      await prefs.remove(REFRESH_TOKEN_KEY);
    }
    return null;
  }

  // Clear all tokens (for logout)
  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(JWT_KEY);
    await prefs.remove(REFRESH_TOKEN_KEY);
  }
}

