import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synchronized/synchronized.dart';
import 'token_manager.dart';

class AuthInterceptor extends Interceptor {
  final Dio dio;
  final TokenManager tokenManager;
  // Add a lock to prevent multiple token refreshes
  final Lock _refreshTokenLock = Lock();
  bool _isRefreshing = false;

  AuthInterceptor({required this.dio, required this.tokenManager});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Skip adding token for refresh token requests to avoid circular dependencies
    if (options.path.contains('refresh-token')) {
      return handler.next(options);
    }

    final token = await tokenManager.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Only handle 401 errors and avoid infinite retry loops
    if (err.response?.statusCode == 401 && !_isRefreshRequest(err.requestOptions)) {
      // Use the lock to prevent multiple simultaneous token refreshes
      return _refreshTokenLock.synchronized(() async {
        try {
          // Avoid multiple refresh attempts
          if (_isRefreshing) {
            // If we're already refreshing, wait a bit and try again with current token
            await Future.delayed(Duration(milliseconds: 500));
            final currentToken = await tokenManager.getToken();
            if (currentToken != null && currentToken != err.requestOptions.headers['Authorization']?.split(' ').last) {
              // Token has been refreshed, retry with new token
              final options = err.requestOptions;
              options.headers['Authorization'] = 'Bearer $currentToken';

              try {
                final response = await dio.fetch(options);
                return handler.resolve(response);
              } catch (e) {
                print("❌ Retry with new token failed: $e");
              }
            }
            return handler.next(err);
          }

          _isRefreshing = true;

          // Token is still the same that caused the error, try to refresh
          final newToken = await tokenManager.refreshToken();

          if (newToken != null) {
            // Retry the original request with the new token
            final options = err.requestOptions;
            options.headers['Authorization'] = 'Bearer $newToken';

            try {
              final response = await dio.fetch(options);
              _isRefreshing = false;
              return handler.resolve(response);
            } catch (e) {
              print("❌ Retry with new token failed: $e");
              _isRefreshing = false;
              return handler.reject(
                  DioException(
                    requestOptions: err.requestOptions,
                    error: e,
                    message: "Retry failed after token refresh",
                  )
              );
            }
          }

          _isRefreshing = false;
        } catch (e) {
          print("❌ Error during token refresh: $e");
          _isRefreshing = false;
        }

        // If we reach here, token refresh failed or retry failed
        return handler.next(err);
      });
    }

    // For other errors, just pass them through
    return handler.next(err);
  }

  // Helper to check if this is a refresh token request
  bool _isRefreshRequest(RequestOptions options) {
    return options.path.contains('refresh-token');
  }
}


