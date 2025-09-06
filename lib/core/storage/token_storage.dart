// TokenStorage: تخزين آمن مع cache في الذاكرة لتقليل I/O المتكرر.
// يستخدم flutter_secure_storage لكنه يقبل نسخة حقنية لتسهيل الاختبار.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _key = 'auth_token';
  final FlutterSecureStorage _storage;

  // in-memory cache لتقليل قراءات native I/O لكل request.
  String? _cachedToken;

  TokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  // حفظ التوكن وتحديث الكاش
  Future<void> saveToken(String token) async {
    // قد يرمي write استثناء؛ دعه يترمى للمستدعي ليتعامل مع الفشل
    await _storage.write(key: _key, value: token);
    _cachedToken = token;
  }

  // قراءة التوكن: أولًا من الكاش، وإلا قراءة من التخزين الآمن وتخزينها في الكاش
  Future<String?> readToken() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) {
      return _cachedToken;
    }
    final t = await _storage.read(key: _key);
    _cachedToken = t;
    return t;
  }

  // مسح التوكن (على logout أو عند 401)
  Future<void> clear() async {
    await _storage.delete(key: _key);
    _cachedToken = null;
  }

  // للسماح بالوصول السريع دون I/O (يُستخدم داخل interceptor إن وُجد)
  // قد يكون null إن لم تُقرأ بعد
  String? get cachedToken => _cachedToken;
}
