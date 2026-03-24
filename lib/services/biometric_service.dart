import 'package:local_auth/local_auth.dart';

class BiometricService {

  static final LocalAuthentication auth = LocalAuthentication();

  static Future<bool> authenticate() async {
    try {

      bool canCheck = await auth.canCheckBiometrics;
      bool supported = await auth.isDeviceSupported();

      print("canCheck: $canCheck");
      print("supported: $supported");

      List<BiometricType> types = await auth.getAvailableBiometrics();
      print("Available: $types");

      if (!supported) {
        print("❌ Device not supported");
        return false;
      }

      /// 🔥 IMPORTANT CHANGE HERE
      return await auth.authenticate(
        localizedReason: "Authenticate to continue",
        options: const AuthenticationOptions(
          biometricOnly: false, // ✅ allow PIN / pattern fallback
          stickyAuth: true,
        ),
      );

    } catch (e) {
      print("ERROR: $e");
      return false;
    }
  }
}