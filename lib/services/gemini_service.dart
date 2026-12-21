import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class GeminiService {
  static const String _prefKey = 'novatrex_gemini_api_key';
  static const String _envApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  static String? _cachedApiKey;

  // قراءة مفتاح API بأمان ودائم
  static Future<String> getApiKey() async {
    if (_cachedApiKey != null && _cachedApiKey!.isNotEmpty) {
      return _cachedApiKey!;
    }
    if (_envApiKey.isNotEmpty) {
      _cachedApiKey = _envApiKey;
      return _envApiKey;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      _cachedApiKey = prefs.getString(_prefKey) ?? '';
    } catch (_) {
      _cachedApiKey = '';
    }
    return _cachedApiKey!;
  }

  // حفظ مفتاح API بشكل دائم
  static Future<void> setApiKey(String key) async {
    _cachedApiKey = key.trim();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, _cachedApiKey!);
    } catch (_) {}
  }

  // السجل الداخلي للأخطاء
  static final List<Map<String, dynamic>> _internalErrorLogs = [];
  static List<Map<String, dynamic>> get internalErrorLogs => List.unmodifiable(_internalErrorLogs);

  static void _logDiagnostic(String model, String apiVer, int statusCode, int durationMs, String responseBody) {
    final entry = {
      "timestamp": DateTime.now().toIso8601String(),
      "model": model,
      "apiVersion": apiVer,
      "statusCode": statusCode,
      "durationMs": durationMs,
      "response": responseBody,
    };
    _internalErrorLogs.add(entry);
    // ignore: avoid_print
    print("🔍 [GEMINI DIAGNOSTIC]: Model=$model | API=$apiVer | Status=$statusCode | Time=${durationMs}ms | Body=$responseBody");
  }

  // إرسال سجل المحادثة الكامل للحفاظ على السياق (Multi-turn conversational context)
  static Future<String> generateResponse(List<Map<String, String>> history) async {
    final key = await getApiKey();
    if (key.isEmpty) {
      return "⚠️ مرحباً بك! لم تقم بإدخال مفتاح Google Gemini API بعد.\n\n"
          "الرجاء إدخال المفتاح مرة واحدة فقط من خلال (إعدادات التطبيق -> إعداد مفتاح Google Gemini API)، وسيبقى محفوظاً ومفعلاً حتى بعد إغلاق التطبيق.";
    }

    // بناء قائمة المحتويات مع ضمان أن تبدأ المحادثة بدور user حصرياً
    final List<Map<String, dynamic>> contents = [];
    bool hasStartedUser = false;

    for (var msg in history) {
      final role = msg["role"] == "user" ? "user" : "model";
      final text = msg["content"] ?? "";
      if (text.isNotEmpty) {
        if (!hasStartedUser) {
          if (role == "user") {
            hasStartedUser = true;
          } else {
            continue;
          }
        }
        contents.add({
          "role": role,
          "parts": [{"text": text}]
        });
      }
    }

    if (contents.isEmpty) {
      return "لا توجد رسائل صالحة لإرسالها.";
    }

    // استخدام نموذج gemini-3.8-flash عبر v1 و v1beta
    final List<Map<String, String>> targetEndpoints = [
      {"apiVersion": "v1", "model": "gemini-3.8-flash"},
      {"apiVersion": "v1beta", "model": "gemini-3.8-flash"},
    ];

    String? lastServerErrorMessage;
    int? lastStatusCode;

    for (var endpoint in targetEndpoints) {
      final apiVer = endpoint["apiVersion"]!;
      final modelName = endpoint["model"]!;

      try {
        final url = Uri.parse(
          'https://generativelanguage.googleapis.com/$apiVer/models/$modelName:generateContent?key=$key',
        );

        final stopwatch = Stopwatch()..start();
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "contents": contents
          }),
        ).timeout(const Duration(seconds: 30));
        stopwatch.stop();

        _logDiagnostic(modelName, apiVer, response.statusCode, stopwatch.elapsedMilliseconds, response.body);
        lastStatusCode = response.statusCode;

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final candidates = data["candidates"] as List?;
          if (candidates != null && candidates.isNotEmpty) {
            final content = candidates[0]["content"];
            final parts = content["parts"] as List?;
            if (parts != null && parts.isNotEmpty) {
              return parts[0]["text"] as String? ?? "لم يتم استلام نص من نموذج الذكاء الاصطناعي.";
            }
          }
          return "استجابة فارغة من الخدمة.";
        } else {
          try {
            final errJson = jsonDecode(response.body);
            if (errJson["error"] != null && errJson["error"]["message"] != null) {
              lastServerErrorMessage = errJson["error"]["message"];
            }
          } catch (_) {}

          // إذا كان الخطأ 404 أو 429 أو 503، نجرب النقطة التالية في القائمة
          if (response.statusCode == 404 || response.statusCode == 429 || response.statusCode == 503 || response.statusCode == 400) {
            continue;
          }

          if (response.statusCode == 401 || response.statusCode == 403) {
            return "⚠️ مفتاح API غير صالح أو غير مصرح له بالوصول (رمز 401/403). يرجى التحقق من المفتاح في إعدادات التطبيق.";
          }
        }
      } catch (e) {
        // ignore: avoid_print
        print("🛡️ [GEMINI EXCEPTION]: Model=$modelName | API=$apiVer | Error=$e");
      }
    }

    if (lastServerErrorMessage != null && lastServerErrorMessage.isNotEmpty) {
      return "⚠️ خطأ في الاتصال (رمز $lastStatusCode): $lastServerErrorMessage";
    }

    return "عذراً، تعذر الاتصال بخدمة الذكاء الاصطناعي (رمز الاستجابة: ${lastStatusCode ?? 'غير معروف'}). يرجى التحقق من صحة مفتاح API.";
  }
}
