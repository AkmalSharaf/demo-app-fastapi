import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/auth_response.dart';

/// Authentication Service
/// Handles all API calls related to authentication
class AuthService {
  late final Dio _dio;
  
  AuthService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectionTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: ApiConfig.headers,
      ),
    );
    
    // Add logging interceptor for debugging
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => debugPrint('DIO: $obj'),
      ),
    );
  }
  
  /// Register a new user
  /// 
  /// [fullName] - User's full name
  /// [email] - User's email address
  /// [password] - User's password
  /// [confirmPassword] - Password confirmation
  /// 
  /// Returns AuthResponse with success status
  /// Throws DioException on network errors
  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.registerEndpoint,
        data: {
          'full_name': fullName,
          'email': email,
          'password': password,
          'confirm_password': confirmPassword,
        },
      );
      
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }
  
  /// Login an existing user
  /// 
  /// [email] - User's email address
  /// [password] - User's password
  /// 
  /// Returns AuthResponse with user data and token
  /// Throws DioException on network errors
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConfig.loginEndpoint,
        data: {
          'email': email,
          'password': password,
        },
      );
      
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }
  
  /// Handle Dio errors and convert to AuthResponse
  AuthResponse _handleDioError(DioException e) {
    String message;
    
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        message = 'Connection timeout. Please check your internet connection.';
        break;
      case DioExceptionType.sendTimeout:
        message = 'Request timeout. Please try again.';
        break;
      case DioExceptionType.receiveTimeout:
        message = 'Server response timeout. Please try again.';
        break;
      case DioExceptionType.badResponse:
        // Handle specific status codes
        message = _extractErrorMessage(e.response?.data);
        break;
      case DioExceptionType.cancel:
        message = 'Request was cancelled.';
        break;
      case DioExceptionType.connectionError:
        message = 'Cannot connect to server. Please check your internet connection.';
        break;
      default:
        message = 'An unexpected error occurred. Please try again.';
    }
    
    return AuthResponse(
      success: false,
      message: message,
    );
  }
  
  /// Extract error message from response data
  String _extractErrorMessage(dynamic data) {
    if (data == null) {
      return 'Server error occurred.';
    }
    
    if (data is Map<String, dynamic>) {
      // Try to get 'detail' first (FastAPI default)
      if (data.containsKey('detail')) {
        return data['detail'].toString();
      }
      // Try 'message'
      if (data.containsKey('message')) {
        return data['message'].toString();
      }
    }
    
    return 'Server error occurred.';
  }
}