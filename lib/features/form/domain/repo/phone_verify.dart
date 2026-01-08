import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PhoneVerificationService {
  final Dio dio;
  final SharedPreferences prefs;

  PhoneVerificationService({required this.dio, required this.prefs});

  Future<Map<String, dynamic>> verifyPhoneNumber(String phoneNumber) async {
    final jwt = prefs.getString('jwt');
    final hospitalId = prefs.getInt('hospital_id');

    if (jwt == null || hospitalId == null) {
      throw Exception('Authentication error');
    }

    dio.options.headers['Authorization'] = 'Bearer $jwt';

    final String url =
        'http://13.127.182.118:8080/auth/verifyMobileNumber?mobileNumber=$phoneNumber&hospitalId=$hospitalId';

    final response = await dio.get(url);

    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to verify phone number');
    }
  }
}
