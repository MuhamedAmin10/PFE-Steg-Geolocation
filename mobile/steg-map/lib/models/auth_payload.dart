import 'user_profile.dart';

class AuthPayload {
  AuthPayload({
    required this.token,
    required this.user,
  });

  final String token;
  final UserProfile user;

  factory AuthPayload.fromJson(Map<String, dynamic> json) {
    return AuthPayload(
      token: (json['token'] ?? '') as String,
      user: UserProfile.fromJson((json['user'] ?? <String, dynamic>{}) as Map<String, dynamic>),
    );
  }
}
