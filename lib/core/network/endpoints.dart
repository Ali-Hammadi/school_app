class Endpoints {
  // عدّل BASE_URL حسب باك-إند Django على PythonAnywhere
  static const String baseUrl = "http://192.168.1.9:8000";

  // أمثلة مسارات (عدّلها لتطابق Django URLs)
  static const String login = "/api/auth/login/";
  static const String register = "/api/auth/register/";
  static const String profile = "/api/auth/me/";
}
