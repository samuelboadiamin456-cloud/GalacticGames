class User {
  final String id;
  final String email;
  final String username;
  final String? role;
  final String? jwtToken;

  User({
    required this.id,
    required this.email,
    required this.username,
    this.role,
    this.jwtToken,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      username: json['username'] as String,
      role: json['role'] as String?,
      jwtToken: json['token'] as String?,
    );
  }
}