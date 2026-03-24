import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionService {

  static const storage = FlutterSecureStorage();

  /// SAVE USER + SESSION
  static Future<void> saveUser(String name, String mobile) async {
    await storage.write(key: "name", value: name);
    await storage.write(key: "mobile", value: mobile);
    await storage.write(key: "logged_in", value: "true");
  }

  /// ENABLE BIOMETRIC FOR USER
  static Future<void> enableBiometric() async {
    await storage.write(key: "biometric_enabled", value: "true");
  }

  static Future<bool> isBiometricEnabled() async {
    return await storage.read(key: "biometric_enabled") == "true";
  }

  /// GET USER
  static Future<Map<String, String?>> getUser() async {
    return {
      "name": await storage.read(key: "name"),
      "mobile": await storage.read(key: "mobile"),
    };
  }

  static Future<bool> isLoggedIn() async {
    return await storage.read(key: "logged_in") == "true";
  }

  static Future<void> logout() async {
    await storage.deleteAll();
  }
}