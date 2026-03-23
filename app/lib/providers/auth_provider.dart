import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Auth Provider - State Management for Authentication
/// Uses ChangeNotifier for reactive state updates with Provider
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  
  // State variables
  bool _isLoading = false;
  UserModel? _currentUser;
  String? _errorMessage;
  bool _isAuthenticated = false;
  
  AuthProvider({AuthService? authService}) 
      : _authService = authService ?? AuthService();
  
  // Getters
  bool get isLoading => _isLoading;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  
  /// Register a new user
  /// 
  /// [fullName] - User's full name
  /// [email] - User's email address
  /// [password] - User's password
  /// [confirmPassword] - Password confirmation
  /// 
  /// Returns true if registration successful
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    // Validate inputs
    if (fullName.trim().isEmpty) {
      _setError('Please enter your full name');
      return false;
    }
    
    if (email.trim().isEmpty) {
      _setError('Please enter your email address');
      return false;
    }
    
    if (password.isEmpty) {
      _setError('Please enter a password');
      return false;
    }
    
    if (password.length < 6) {
      _setError('Password must be at least 6 characters');
      return false;
    }
    
    if (password != confirmPassword) {
      _setError('Passwords do not match');
      return false;
    }
    
    // Validate email format
    if (!isValidEmail(email)) {
      _setError('Please enter a valid email address');
      return false;
    }
    
    // Set loading state
    _setLoading(true);
    clearError();
    
    try {
      // Call API
      final response = await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      
      if (response.success && response.user != null) {
        _currentUser = response.user;
        _isAuthenticated = true;
        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Login an existing user
  /// 
  /// [email] - User's email address
  /// [password] - User's password
  /// 
  /// Returns true if login successful
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    // Validate inputs
    if (email.trim().isEmpty) {
      _setError('Please enter your email address');
      return false;
    }
    
    if (password.isEmpty) {
      _setError('Please enter your password');
      return false;
    }
    
    // Validate email format
    if (!isValidEmail(email)) {
      _setError('Please enter a valid email address');
      return false;
    }
    
    // Set loading state
    _setLoading(true);
    clearError();
    
    try {
      // Call API
      final response = await _authService.login(
        email: email,
        password: password,
      );
      
      if (response.success && response.user != null) {
        _currentUser = response.user;
        _isAuthenticated = true;
        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Logout current user
  void logout() {
    _currentUser = null;
    _isAuthenticated = false;
    clearError();
    notifyListeners();
  }
  
  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  /// Validate email format
  bool isValidEmail(String email) {
    // Simple email validation
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }
  
  // Private helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
  
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }
}