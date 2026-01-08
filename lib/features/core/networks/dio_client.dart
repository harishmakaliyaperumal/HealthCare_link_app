import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_interceptor.dart';
import 'token_manager.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;

  late Dio dio;
  late TokenManager tokenManager;

  DioClient._internal() {
    tokenManager = TokenManager();

    dio = Dio(
      BaseOptions(
        // Use baseUrl for API endpoints, but exclude auth endpoints
        baseUrl: 'http://35.154.204.85', // Form extraction API
        connectTimeout: Duration(seconds: 15),
        receiveTimeout: Duration(seconds: 30),
        validateStatus: (status) {
          return status != null && status < 500; // Don't throw errors for 4xx responses
        },
      ),
    );

    // Add logging interceptor for debugging
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
      requestHeader: true,
      responseHeader: true,
    ));

    // Add auth interceptor
    dio.interceptors.add(AuthInterceptor(dio: dio, tokenManager: tokenManager));
  }

  // Method for specifically accessing the auth server
  Dio getAuthDio() {
    final authDio = Dio(
      BaseOptions(
        baseUrl: 'http://13.127.182.118:8080',
        connectTimeout: Duration(seconds: 15),
        receiveTimeout: Duration(seconds: 30),
      ),
    );

    // Add logging for auth requests too
    authDio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));

    return authDio;
  }

  // Convenience methods
  Future<Response> get(String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response> post(String path, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  // Method to upload files
  Future<Response> uploadFile(String path, FormData formData, {
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) {
    return dio.post(
      path,
      data: formData,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
    );
  }
}


