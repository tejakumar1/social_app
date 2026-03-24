import 'dart:ui';
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/session_service.dart';
import '../services/biometric_service.dart';
import 'home_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  // States
  bool otpSent = false;
  bool otpVerified = false;
  bool loading = false;
  bool enableBiometric = false;
  bool termsAccepted = false;

  String status = "";
  bool usernameAvailable = false;
  bool checkingUsername = false;

  Timer? _debounceTimer;
  Set<String> usedUsernames = {};

  @override
  void initState() {
    super.initState();
    // 🔥 8-CHAR READABLE USERNAME ON LOAD
    nameController.text = generateReadableUsername();
    Future.delayed(const Duration(milliseconds: 500), () {
      checkUsernameAvailability(nameController.text.trim());
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    nameController.dispose();
    mobileController.dispose();
    otpController.dispose();
    super.dispose();
  }

  /// 🔥 8-CHAR READABLE USERNAME (large numbers + letters)
  String generateReadableUsername() {
    final rand = Random();
    final numbers = rand.nextInt(9000) + 1000; // 4-digit large number
    final letters = List.generate(4, (i) => 
      String.fromCharCode(97 + rand.nextInt(26))).join(); // 4 letters
    return "user${numbers.toString()}${letters}";
  }

  /// 🔥 USERNAME CHECK
  void checkUsernameAvailability(String username) async {
    final trimmed = username.trim();
    if (trimmed.isEmpty || loading) return;

    setState(() {
      checkingUsername = true;
      usernameAvailable = false;
    });

    await Future.delayed(const Duration(milliseconds: 300));
    final available = !usedUsernames.contains(trimmed);

    setState(() {
      usernameAvailable = available;
      checkingUsername = false;
    });

    if (available) HapticFeedback.lightImpact();
    else if (trimmed.isNotEmpty) HapticFeedback.mediumImpact();
  }

  /// 🔥 OTP
  void onMobileChanged(String value) {
    final phone = value.trim();
    if (phone.length == 10 && !otpSent) {
      setState(() {
        otpSent = true;
        status = "OTP sent successfully";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP: 222222")),
      );
    } else if (phone.length < 10) {
      setState(() {
        otpSent = false;
        otpVerified = false;
        otpController.clear();
        status = "";
      });
    }
  }

  void onOtpChanged(String value) {
    final otp = value.trim();
    if (otp.length == 6) {
      if (otp == "222222") {
        setState(() {
          otpVerified = true;
          status = "OTP Verified ✅";
        });
      } else {
        setState(() => status = "Invalid OTP ❌");
      }
    } else {
      setState(() => otpVerified = false);
    }
  }

  /// 🔥 REGISTER
  void register() async {
    if (!otpVerified || !termsAccepted) {
      showSnackbar("Complete all steps");
      return;
    }

    final nameValue = nameController.text.trim();
    if (nameValue.isEmpty) {
      showSnackbar("Enter username");
      return;
    }

    setState(() {
      loading = true;
      status = "Creating account...";
    });

    await Future.delayed(const Duration(milliseconds: 800));
    if (usedUsernames.contains(nameValue)) {
      setState(() {
        loading = false;
        status = "Username taken ❌";
      });
      showSnackbar("Username already used");
      return;
    }

    usedUsernames.add(nameValue);
    await SessionService.saveUser(nameValue, mobileController.text.trim());

    setState(() => status = "Welcome $nameValue! ✅");

    if (enableBiometric) {
      setState(() => status = "Set up biometric...");
      await Future.delayed(const Duration(milliseconds: 800));
      final success = await BiometricService.authenticate();
      if (success) {
        await SessionService.enableBiometric();
        setState(() => status = "Ready! ✅");
      }
    }

    setState(() => loading = false);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void showSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  Widget background() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A0A12), Color(0xFF141427), Color(0xFF1E1B3A)],
        ),
      ),
    );
  }

  Widget glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: child,
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.white54),
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54),
      filled: true,
      fillColor: Colors.white.withOpacity(0.03),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusColor: Colors.deepPurple,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Stack(
          children: [
            background(),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Header
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.deepPurple.withOpacity(0.6),
                            blurRadius: 50,
                          ),
                        ],
                      ),
                      child: const CircleAvatar(
                        radius: 36,
                        backgroundColor: Color(0xFF111118),
                        child: Icon(Icons.person_add, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      "Create Account",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),

                    if (status.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          status,
                          style: const TextStyle(
                            color: Colors.orangeAccent,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 25),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: glassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 🔥 USERNAME (8 chars readable + refresh)
                            Stack(
                              alignment: Alignment.centerRight,
                              children: [
                                TextField(
                                  controller: nameController,
                                  onChanged: (value) => Future.delayed(
                                    const Duration(milliseconds: 300),
                                    () => checkUsernameAvailability(value.trim()),
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16, // Larger readable text
                                  ),
                                  decoration: _decoration("Username", Icons.person),
                                ),
                                if (checkingUsername)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.8,
                                        valueColor: const AlwaysStoppedAnimation(Colors.white70),
                                      ),
                                    ),
                                  )
                                else if (nameController.text.trim().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: Icon(
                                      usernameAvailable ? Icons.check_circle : Icons.error,
                                      color: usernameAvailable ? Colors.green : Colors.red,
                                      size: 18,
                                    ),
                                  ),
                              ],
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 4, left: 12),
                                    child: Text(
                                      "Tap refresh for new username",
                                      style: TextStyle(color: Colors.white54, fontSize: 11),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    nameController.text = generateReadableUsername();
                                    checkUsernameAvailability(nameController.text.trim());
                                    HapticFeedback.lightImpact();
                                  },
                                  icon: const Icon(Icons.refresh, color: Colors.white54, size: 18),
                                  tooltip: "New username",
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // 🔥 MOBILE
                            TextField(
                              controller: mobileController,
                              keyboardType: TextInputType.phone,
                              onChanged: onMobileChanged,
                              style: const TextStyle(color: Colors.white),
                              decoration: _decoration("Mobile Number", Icons.phone),
                            ),
                            if (otpSent) ...[
                              const SizedBox(height: 16),
                              TextField(
                                controller: otpController,
                                keyboardType: TextInputType.number,
                                onChanged: onOtpChanged,
                                style: const TextStyle(color: Colors.white),
                                decoration: _decoration("OTP", Icons.lock),
                              ),
                            ],

                            // 🔥 BIOMETRIC
                            if (otpVerified) ...[
                              const SizedBox(height: 8),
                              SwitchListTile(
                                value: enableBiometric,
                                onChanged: (v) => setState(() => enableBiometric = v),
                                title: const Text(
                                  "Enable Biometrics",
                                  style: TextStyle(color: Colors.white),
                                ),
                                secondary: const Icon(Icons.fingerprint, color: Colors.deepPurple),
                              ),
                            ],

                            // 🔥 TERMS
                            const SizedBox(height: 16),
                            CheckboxListTile(
                              value: termsAccepted,
                              onChanged: (v) => setState(() => termsAccepted = v!),
                              title: Text(
                                "I agree to Terms & Privacy",
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                              ),
                              subtitle: const Text(
                                "Required",
                                style: TextStyle(color: Colors.white54, fontSize: 10),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                              activeColor: const Color(0xFF8A2BE2),
                              checkColor: Colors.white,
                              contentPadding: EdgeInsets.zero,
                            ),

                            const SizedBox(height: 20),

                            // 🔥 BUTTON
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF8A2BE2), Color(0xFF6A5ACD)],
                                ),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: ElevatedButton(
                                onPressed: loading ? null : register,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: loading
                                    ? const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation(Colors.white),
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Text("Creating...", style: TextStyle(color: Colors.white)),
                                        ],
                                      )
                                    : const Text(
                                        "Create Account",
                                        style: TextStyle(color: Colors.white, fontSize: 16),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.center,
                              child: TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text(
                                  "Already have account? Login",
                                  style: TextStyle(color: Colors.white54),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
