// import 'package:dio/dio.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class LoginRepository {
//   final Dio _dio = Dio();
//
//   Future<bool> login(String emailId, String password) async {
//     const String url = 'http://13.127.182.118:8080/auth/login';
//
//     try {
//       final response = await _dio.post(
//         url,
//         data: {"emailId": emailId, "password": password},
//       );
//       if (response.statusCode == 200 && response.data != null) {
//         print("Login successful: ${response.data}");
//
//         // Extract values
//         String jwt = response.data['jwt'];
//         String token = response.data['token'];
//         int id = response.data['id'];
//
//         // Save to SharedPreferences
//         SharedPreferences prefs = await SharedPreferences.getInstance();
//         await prefs.setString('jwt', jwt);
//         await prefs.setString('token', token);
//         await prefs.setInt('user_id', id);
//
//
//         return true;
//       } else {
//         print("Login failed: ${response.statusMessage}");
//         return false;
//       }
//     } catch (e) {
//       print("Error: $e");
//       rethrow;
//     }
//   }
// }




import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginRepository {
  static const String _baseUrl = 'http://13.127.182.118:8080/auth/login';
  static const Duration _timeout = Duration(seconds: 30);

  Future<Map<String, dynamic>> login(String emailId, String password) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'emailId': emailId,
          'password': password,
        }),
      ).timeout(_timeout);

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        // Validate response data
        if (responseData.isEmpty) {
          throw Exception('Invalid response from server');
        }

        // Save data to SharedPreferences
        await _saveLoginData(responseData);
        return responseData;

      } else if (response.statusCode == 401) {
        // Handle unauthorized specifically
        throw Exception("Invalid email or password");

      } else if (response.statusCode == 400) {
        // Handle bad request
        try {
          final errorData = jsonDecode(response.body);
          throw Exception(errorData['message'] ?? 'Invalid request');
        } catch (jsonError) {
          throw Exception('Invalid request format');
        }

      } else if (response.statusCode == 500) {
        throw Exception('Server error. Please try again later');

      } else if (response.statusCode == 404) {
        throw Exception('Service not available');

      } else {
        // Handle other status codes
        try {
          final errorData = jsonDecode(response.body);
          throw Exception(errorData['message'] ?? 'Login failed. Please try again');
        } catch (jsonError) {
          throw Exception('Network error. Please check your connection');
        }
      }

    } on TimeoutException {
      throw Exception('Connection timeout. Please check your internet connection');
    } on FormatException {
      throw Exception('Invalid server response');
    } on http.ClientException {
      throw Exception('Network error. Please check your connection');
    } catch (e) {
      // Handle any other exceptions
      if (e.toString().contains('Exception:')) {
        rethrow; // Re-throw our custom exceptions as-is
      } else {
        throw Exception('An unexpected error occurred: ${e.toString()}');
      }
    }
  }

  Future<void> _saveLoginData(Map<String, dynamic> responseData) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      // Save JWT token
      if (responseData.containsKey('jwt') && responseData['jwt'] != null) {
        await prefs.setString('jwt', responseData['jwt'].toString());
      }

      // Save user token
      if (responseData.containsKey('token') && responseData['token'] != null) {
        await prefs.setString('token', responseData['token'].toString());
      }

      // Save user ID
      if (responseData.containsKey('id') && responseData['id'] != null) {
        await prefs.setInt('user_id', int.tryParse(responseData['id'].toString()) ?? 0);
      }

      // Save hospital ID
      if (responseData.containsKey('hospitalId') && responseData['hospitalId'] != null) {
        await prefs.setInt('hospital_id', int.tryParse(responseData['hospitalId'].toString()) ?? 0);
      }

      // Save user type
      if (responseData.containsKey('userType') && responseData['userType'] != null) {
        await prefs.setString('user_type', responseData['userType'].toString());
      }

      // Save hospital name
      if (responseData.containsKey('hospitalName') && responseData['hospitalName'] != null) {
        await prefs.setString('hospital_name', responseData['hospitalName'].toString());
      }

      // Save email ID
      if (responseData.containsKey('emailId') && responseData['emailId'] != null) {
        await prefs.setString('email_id', responseData['emailId'].toString());
      }

    } catch (e) {
      print('Error saving login data: $e');
      // Don't throw here as login was successful, just log the error
    }
  }

  // Method to check if user is logged in
  Future<bool> isLoggedIn() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? jwt = prefs.getString('jwt');
      final String? token = prefs.getString('token');
      return jwt != null && jwt.isNotEmpty && token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Method to get saved user data
  Future<Map<String, dynamic>> getUserData() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return {
        'jwt': prefs.getString('jwt'),
        'token': prefs.getString('token'),
        'user_id': prefs.getInt('user_id'),
        'hospital_id': prefs.getInt('hospital_id'),
        'user_type': prefs.getString('user_type'),
        'hospital_name': prefs.getString('hospital_name'),
        'email_id': prefs.getString('email_id'),
      };
    } catch (e) {
      return {};
    }
  }

  // Method to logout (clear saved data)
  Future<void> logout() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      print('Error during logout: $e');
    }
  }
}



