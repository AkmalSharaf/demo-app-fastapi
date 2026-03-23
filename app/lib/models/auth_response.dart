import 'user_model.dart';

/// Authentication Response Model
/// Represents the response from login/register API calls
class AuthResponse {
  final bool success;
  final String message;
  final UserModel? user;
  final String? token;

  AuthResponse({
    required this.success,
    required this.message,
    this.user,
    this.token,
  });

  /// Create AuthResponse from JSON
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      user: json['user'] != null 
          ? UserModel.fromJson(json['user']) 
          : null,
      token: json['token'],
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'user': user?.toJson(),
      'token': token,
    };
  }

  @override
  String toString() {
    return 'AuthResponse(success: $success, message: $message, user: $user)';
  }
}