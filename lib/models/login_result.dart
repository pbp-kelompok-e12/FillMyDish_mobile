class LoginResult {
  const LoginResult({required this.token, this.isModerator = false});

  final String token;
  final bool isModerator;

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    return LoginResult(
      token: json['token'] as String,
      isModerator: (json['is_moderator'] as bool?) ?? false,
    );
  }

  String getToken() {
    return token;
  }
}
