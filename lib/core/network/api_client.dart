// ApiClient: غلاف فوق Dio. مسؤول عن:
//  - إضافة Authorization header تلقائياً (باستخدام TokenStorage.cache لتقليل I/O)
//  - تحويل DioException إلى استثناءات المشروع (AuthException / ServerException)
//  - مسح التوكن تلقائياً عند 401 لمنع طلبات فاشلة متكررة
//
// المبدأ: طبقة واحدة فقط مسؤولة عن تحويل أخطاء الشبكة — هذا يمنع ازدواجية المعالجة.
import 'package:dio/dio.dart';
import 'package:tfouki/core/error/exceptions.dart';
import 'package:tfouki/core/storage/token_storage.dart';
import 'endpoints.dart';

class ApiClient {
  final Dio dio;
  final TokenStorage tokenStorage;

  ApiClient({Dio? dio, required this.tokenStorage})
    : dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: Endpoints.baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 15),
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          ) {
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            // حاول الحصول على التوكن من الكاش أولاً لتقليل I/O
            var token = tokenStorage.cachedToken;
            if (token == null || token.isEmpty) {
              // قراءة واحدة إن لم يكن موجودًا في الكاش
              token = await tokenStorage.readToken();
            }
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } catch (e) {
            // سجل تحذير في بيئة التطوير لكن لا توقف الطلب
            // debugPrint('Token read failed: $e');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (err, handler) async {
          // سياسة: عند 401 نمسح التوكن محليًا لحماية نفسنا من محاولات متكررة
          final status = (err.response?.statusCode);
          if (status == 401) {
            try {
              await tokenStorage.clear();
            } catch (_) {
              // تجاهل أخطاء المسح هنا، لكن من الأفضل تسجيلها في dev
            }
          }
          handler.next(err);
        },
      ),
    );
  }

  // === wrapper methods: كل منها يتحول DioException إلى Exceptions المشروع ===
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  // تحويل مركزي للأخطاء
  Never _handleDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final serverMessage =
        _extractMessageFromResponse(error.response) ?? error.message;

    if (statusCode == 401) {
      // مصادقة فاشلة؛ ارفع AuthException ليتم التعامل معها أعلى (Cubit/Repository)
      throw AuthException(serverMessage ?? 'Unauthorized');
    }

    // مهلات الاتصال
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      throw ServerException(
        'انتهى وقت الاتصال، تحقق من اتصال الإنترنت',
        statusCode: statusCode,
      );
    }

    // أخطاء الرد/شهادة/غير معروف
    throw ServerException(
      serverMessage ?? 'خطأ في الخادم',
      statusCode: statusCode,
    );
  }

  // استخراج رسالة مفيدة من response body (يدعم Map / List / String)
  String? _extractMessageFromResponse(Response? response) {
    try {
      final data = response?.data;
      if (data == null) return null;

      // إذا كان String ببساطة أعده
      if (data is String) return data;

      // Map: نبحث عن مفاتيح شائعة
      if (data is Map) {
        if (data['message'] != null) return data['message'].toString();
        if (data['error'] != null) return data['error'].toString();
        if (data['detail'] != null) return data['detail'].toString();

        // errors قد تكون Map أو List أو String
        if (data['errors'] != null) {
          final e = data['errors'];
          if (e is String) return e;
          if (e is List && e.isNotEmpty) return e.first.toString();
          if (e is Map && e.values.isNotEmpty) return e.values.first.toString();
        }

        // في بعض الحالات يكون الجسم نفسه خريطة من الحقول => نخلق تمثيل مبسط
        // اجمع أول بضعة حقول نصية لرسالة مختصرة
        final parts = <String>[];
        data.forEach((k, v) {
          if (v == null) return;
          if (v is String || v is num || v is bool) {
            parts.add('$k: $v');
          } else if (v is List && v.isNotEmpty) {
            parts.add('$k: ${v.first}');
          } else if (v is Map && v.values.isNotEmpty) {
            final first = v.values.first;
            parts.add('$k: ${first.toString()}');
          }
        });
        if (parts.isNotEmpty) return parts.take(3).join(' | ');
      }

      // Fallthrough
      return null;
    } catch (_) {
      return null;
    }
  }
}
