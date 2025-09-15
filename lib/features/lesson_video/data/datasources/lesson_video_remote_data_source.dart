import 'package:dio/dio.dart';
import 'package:tfouki/core/error/exceptions.dart';
import 'package:tfouki/core/network/endpoints.dart';
import 'package:tfouki/features/lesson_video/data/models/lesson_video_model.dart';

abstract class LessonVideoRemoteDataSource {
  Future<List<LessonVideoModel>> getLessonVideos(int lessonId);
}

class LessonVideoRemoteDataSourceImpl implements LessonVideoRemoteDataSource {
  final Dio dio;

  LessonVideoRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<LessonVideoModel>> getLessonVideos(int lessonId) async {
    try {
      final response = await dio.get(
        "${Endpoints.baseUrl}/videos/$lessonId/",
        options: Options(headers: {"Content-Type": "application/json"}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> decoded = response.data as List<dynamic>;
        return decoded.map((json) => LessonVideoModel.fromJson(json)).toList();
      } else if (response.statusCode == 404) {
        // درس بدون فيديوهات
        return [];
      } else {
        throw ServerException(
          "فشل الطلب: ${response.statusMessage ?? 'خطأ غير معروف'}",
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        e.message ?? "خطأ في الاتصال بالخادم",
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException("حدث خطأ غير متوقع: $e");
    }
  }
}
