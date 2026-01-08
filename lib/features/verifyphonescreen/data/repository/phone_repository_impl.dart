import 'package:dio/dio.dart';

class PhoneFormRepository {
  final Dio dio;

  PhoneFormRepository(this.dio);

  Future<int> verifyPhoneNumber({
    required String phoneNumber,
    required String jwt,
    required int hospitalId,
  }) async {
    final url = 'http://13.127.182.118:8080/auth/verifyMobileNumber?mobileNumber=$phoneNumber&hospitalId=$hospitalId';

    final response = await dio.get(url, options: Options(headers: {
      'Authorization': 'Bearer $jwt',
    }));

    if (response.statusCode == 200) {
      final data = response.data;
      return data['statusCode'] ?? -1;
    } else {
      throw Exception('Failed to verify phone number');
    }
  }
}
