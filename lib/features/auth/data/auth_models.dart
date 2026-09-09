/// Ответ бэкенда на регистрацию: данные пользователя.
class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.isPremium = false,
  });

  final int id;
  final String email;
  final String? fullName;
  final bool isPremium;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      isPremium: json['is_premium'] as bool? ?? false,
    );
  }
}

/// Ответ бэкенда на вход: JWT-токен.
class TokenResponse {
  const TokenResponse({required this.accessToken});

  final String accessToken;

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    return TokenResponse(accessToken: json['access_token'] as String);
  }
}
