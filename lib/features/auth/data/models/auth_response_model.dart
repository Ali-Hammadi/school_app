import 'student_model.dart';

class AuthResponseModel {
  final String token;
  final StudentModel user;

  AuthResponseModel({required this.token, required this.user});

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    // دعم الحالات التي يرسل فيها السيرفر: { token: '...', user: {...} }
    // أو { data: { token: '...', user: {...} } }
    final top = (json['data'] is Map)
        ? json['data'] as Map<String, dynamic>
        : json;

    final token = (top['token'] ?? top['access_token'] ?? '') as String;
    final userJson = (top['user'] is Map)
        ? top['user'] as Map<String, dynamic>
        : top;
    // إذا كان
    // top
    // يحتوي مباشرة على
    // user-like fields،
    // استخدم
    // top كـ userJson
    final user = StudentModel.fromJson(Map<String, dynamic>.from(userJson));
    return AuthResponseModel(token: token, user: user);
  }
}
