class LoginResponse {
  final String? token;
  final String? email;
  final String? role;

  LoginResponse({this.token, this.email, this.role});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] ?? json['accessToken'],
      email: json['email'],
      role: json['role'],
    );
  }
}
