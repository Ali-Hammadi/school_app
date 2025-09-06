// Remote data source الآن يستخدم
// ApiClient
// بدلاً من
// Dio مباشرة.
//-----
// AuthException / ServerException
// ApiClient يتولى تحويل أخطاء الشبكة إلى
//-----
import 'package:tfouki/core/error/exceptions.dart';
import 'package:tfouki/core/network/api_client.dart';
import 'package:tfouki/core/network/endpoints.dart';
import 'package:tfouki/features/auth/data/models/auth_response_model.dart';
import 'package:tfouki/features/auth/data/models/student_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login(String email, String password);
  Future<AuthResponseModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });
  Future<StudentModel> getProfile();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;
  AuthRemoteDataSourceImpl(this.apiClient);

  // helper: normalize different body shapes to Map<String, dynamic>
  Map<String, dynamic> _bodyToMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    // In some APIs the actual useful payload nested under 'data' key
    if (data is List) {
      // unlikely for user object; throw for clarity
      throw ServerException('Invalid server response format: expected object');
    }
    throw ServerException('Invalid server response format');
  }

  @override
  Future<AuthResponseModel> login(String email, String password) async {
    // ApiClient.post سيُرمى AuthException/ServerException عند الفشل
    final res = await apiClient.post(
      Endpoints.login,
      data: {'email': email, 'password': password},
    );

    final map = _bodyToMap(res.data);

    // بعض الـ APIs يضعون payload تحت 'data' أو 'user' — حاول التعامل مع تلك الحالات
    final payload = (map['data'] is Map) ? map['data'] : map;
    return AuthResponseModel.fromJson(Map<String, dynamic>.from(payload));
  }

  @override
  Future<AuthResponseModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final res = await apiClient.post(
      Endpoints.register,
      data: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
      },
    );

    final map = _bodyToMap(res.data);
    final payload = (map['data'] is Map) ? map['data'] : map;
    return AuthResponseModel.fromJson(Map<String, dynamic>.from(payload));
  }

  @override
  Future<StudentModel> getProfile() async {
    final res = await apiClient.get(Endpoints.profile);
    final map = _bodyToMap(res.data);
    final payload = (map['data'] is Map) ? map['data'] : map;
    return StudentModel.fromJson(Map<String, dynamic>.from(payload));
  }
}
