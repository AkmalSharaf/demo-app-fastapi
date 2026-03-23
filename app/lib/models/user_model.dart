/// User Model
/// Represents user data in the application
class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String? createdAt;
  final String? token;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.createdAt,
    this.token,
  });

  /// Create UserModel from JSON response
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      createdAt: json['created_at'],
      token: json['token'],
    );
  }

  /// Convert UserModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'created_at': createdAt,
      'token': token,
    };
  }

  @override
  String toString() {
    return 'UserModel(id: $id, fullName: $fullName, email: $email)';
  }
}