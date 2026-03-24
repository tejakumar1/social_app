import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {

  /// 🔥 CHANGE FOR EMULATOR / REAL DEVICE
  static const String baseUrl = "http://10.0.2.2:8000/api/users";

  /// 🔥 REGISTER USER (AUTO USERNAME)
  static Future<bool> register(String mobile) async {
    try {

      final response = await http.post(
        Uri.parse("$baseUrl/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "mobile": mobile
        }),
      );

      return response.statusCode == 200;

    } catch (e) {
      print("Register error: $e");
      return false;
    }
  }

  /// 🔥 LOGIN (MOBILE OR USERNAME)
  static Future<dynamic> login(String identifier) async {
    try {

      final response = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "identifier": identifier // mobile or username
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return null;

    } catch (e) {
      print("Login error: $e");
      return null;
    }
  }
}