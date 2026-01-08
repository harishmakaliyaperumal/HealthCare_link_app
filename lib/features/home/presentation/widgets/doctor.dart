import 'package:dio/dio.dart';
import 'package:healthcare_app/features/core/networks/dio_client.dart';
import 'package:healthcare_app/features/form/data/models/feach_doctor.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../form/data/models/slot_models.dart';

Future<List<Doctor>> fetchDoctorsWithDio(int hospitalId, String jwt) async {
  final dio = Dio();
  try {
    print("Sending request to get doctors...");
    final response = await DioClient().dio.get(
      'http://13.127.182.118:8080/patientDetails/getDoctorListByHospitalId',
      queryParameters: {'hospitalId': hospitalId},
      options: Options(
        headers: {'Authorization': 'Bearer $jwt'},
      ),
    );

    print("Response received: ${response.statusCode}");
    print("Response data: ${response.data}");

    if (response.statusCode == 200 && response.data['status'] == 1) {
      List data = response.data['data'];
      return data.map((e) => Doctor.fromJson(e)).toList();
    } else {
      throw Exception('Invalid response: ${response.data}');
    }
  } catch (e) {
    print("Dio error: $e");
    rethrow;
  }
}


// Function to fetch doctor slots
Future<DoctorSlotsResponse> fetchDoctorSlots(int doctorId, String date) async {
  final prefs = await SharedPreferences.getInstance();
  final jwt = prefs.getString('jwt');

  if (jwt == null) {
    throw Exception('JWT token not found');
  }

  final dio = Dio();
  dio.options.headers['Authorization'] = 'Bearer $jwt';

  try {
    final response = await  DioClient().dio.get(
      'http://13.127.182.118:8080/auth/getDoctorSlotById',
      queryParameters: {
        'userId': doctorId,
        'date': date,
      },
    );

    if (response.statusCode == 200) {
      return DoctorSlotsResponse.fromJson(response.data);
    } else {
      throw Exception('Failed to load doctor slots: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Error fetching doctor slots: $e');
  }
}




