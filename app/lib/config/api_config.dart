/// API Configuration
/// Contains all API-related constants and URLs
class ApiConfig {
  // API Base URL - Change this to match your backend server
  // For Android emulator: Use 10.0.2.2 instead of localhost
  // For iOS simulator: Use localhost or 127.0.0.1
  static const String baseUrl = 'http://10.0.2.2:8000';
  
  // API Endpoints
  static const String registerEndpoint = '/register';
  static const String loginEndpoint = '/login';
  static const String userEndpoint = '/user';
  
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  /// Get full URL for an endpoint
  static String getUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }
  
  /// Get user endpoint URL with user ID
  static String getUserUrl(String userId) {
    return '$baseUrl$userEndpoint/$userId';
  }
}