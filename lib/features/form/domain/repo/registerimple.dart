import 'package:dio/dio.dart';

// class PatientApiService {
//   final Dio _dio = Dio();
//   final String baseUrl = 'http://13.127.182.118:8080';
//
// ///////////////////////
//
// }


Future<Map<String, dynamic>> registerPatientAsForm(Map<String, dynamic> patientData) async {
  try {
    final Dio _dio = Dio();
    final String baseUrl = 'http://13.127.182.118:8080';

    // Print the data we're sending
    print('Patient form data: $patientData');

    // Convert the Map to FormData
    final formData = FormData.fromMap(patientData);

    print('Sending patient form data to API');

    final Response response = await _dio.post(
      '$baseUrl/patientDetails/register',
      data: formData,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
      ),
    );

    print('API Response: ${response.data}');

    return {
      'success': true,
      'data': response.data,
      'message': 'Patient registered successfully'
    };

  }
  on DioException catch (e) {
    print('API Error: ${e.message}');
    print('Error Response: ${e.response?.data}');
    print('Status Code: ${e.response?.statusCode}');

    // Handle different error scenarios
    String errorMessage = 'Failed to register patient';

    if (e.response?.data != null) {
      final responseData = e.response!.data;
      print('Response Data Type: ${responseData.runtimeType}');
      print('Response Data: $responseData');

      if (responseData is Map<String, dynamic>) {
        // Priority order: data -> message -> default
        if (responseData.containsKey('data') &&
            responseData['data'] != null &&
            responseData['data'].toString().isNotEmpty) {
          errorMessage = responseData['data'].toString();
          print('Using data field: $errorMessage');
        } else if (responseData.containsKey('message') &&
            responseData['message'] != null &&
            responseData['message'].toString().isNotEmpty) {
          errorMessage = responseData['message'].toString();
          print('Using message field: $errorMessage');
        }
      } else if (responseData is String && responseData.isNotEmpty) {
        errorMessage = responseData;
        print('Using string response: $errorMessage');
      }
    } else {
      // If no response data, try to extract from error message
      if (e.message != null && e.message!.contains('Email already exists')) {
        errorMessage = 'Email already exists';
      }
    }

    print('Final error message: $errorMessage');

    return {
      'success': false,
      'message': errorMessage,
      'statusCode': e.response?.statusCode ?? 400,
      'errorDetails': e.toString()
    };

  } catch (e) {
    print('Unexpected Error: $e');
    return {
      'success': false,
      'message': 'An unexpected error occurred',
      'errorDetails': e.toString()
    };
  }
}




// Future<Map<String, dynamic>> registerPatientAsForm(Map<String, dynamic> patientData) async {
//   try {
//     final Dio _dio = Dio();
//     final String baseUrl = 'http://13.127.182.118:8080';
//
//     // Print the data we're sending
//     print('Patient form data: $patientData');
//
//     // Convert the Map to FormData
//     final formData = FormData.fromMap(patientData);
//
//     print('Sending patient form data to API');
//     final Response response = await _dio.post(
//       '$baseUrl/patientDetails/register',
//       data: formData,
//       options: Options(
//         contentType: Headers.formUrlEncodedContentType,
//         // Don't set Content-Type header here as Dio will set it automatically for FormData
//       ),
//     );
//
//     print('API Response: ${response.data}');
//     return {
//       'success': true,
//       'data': response.data,
//       'message': 'Patient registered successfully'
//     };
//   } on DioException catch (e) {
//     print('API Error: ${e.message}');
//     print('Error Response: ${e.response?.data}');
//
//     // Check if this is actually a success despite the exception
//     // (Your original code had a "SUCCESS" print statement in the error handler)
//     if (e.response?.statusCode == 200 ||
//         (e.response?.data != null && e.response!.data.toString().contains('success'))) {
//       print('✅ SUCCESS (FormData)');
//       return {
//         'success': true,
//         'message': 'Patient registered successfully',
//         'data': e.response?.data
//       };
//     }
//
//     return {
//       'success': false,
//       'message': e.response?.data?['message'] ?? 'Failed to register patient',
//       'errorDetails': e.toString()
//     };
//   } catch (e) {
//     print('Unexpected Error: $e');
//     return {
//       'success': false,
//       'message': 'An unexpected error occurred',
//       'errorDetails': e.toString()
//     };
//   }
// }

 ///////////////////feach douctor/////////////////









