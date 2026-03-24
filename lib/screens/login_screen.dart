import 'dart:ui';
import 'package:flutter/material.dart';
import 'signup_screen.dart';
import '../services/session_service.dart';
import '../services/biometric_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  /// 🔥 UPDATED: identifier instead of only mobile
  final identifier = TextEditingController();
  final otp = TextEditingController();

  bool otpSent = false;
  String status = "";

  @override
  void initState() {
    super.initState();
    autoBiometricLogin();
  }

  /// 🔐 AUTO BIOMETRIC LOGIN (UNCHANGED)
  Future autoBiometricLogin() async {

    bool enabled = await SessionService.isBiometricEnabled();

    if(enabled){

      setState(() => status = "Use fingerprint to login");

      await Future.delayed(const Duration(milliseconds: 800));

      bool success = await BiometricService.authenticate();

      if(success){
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
        );
      } else {
        setState(() => status = "Tap fingerprint to try again");
      }
    }
  }

  /// 🔥 AUTO OTP SEND (UNCHANGED)
  void onMobileChanged(String value){
    if(value.length == 10 && !otpSent){
      setState(() {
        otpSent = true;
        status = "OTP sent successfully";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP: 222222")),
      );
    }
  }

  /// 🔥 AUTO OTP VERIFY (UPDATED: ALSO ALLOW USERNAME LOGIN)
  void onOtpChanged(String value) async {

    if(value.length == 6){

      if(value == "222222"){

        /// 🔥 CHECK USER (mobile OR username)
        var user = await SessionService.getUser();

        if(identifier.text == user["mobile"] ||
           identifier.text == user["username"]){

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => HomeScreen()),
          );

        } else {
          setState(() => status = "Invalid mobile or username");
        }

      } else {
        setState(() => status = "Invalid OTP");
      }
    }
  }

  /// 🔥 BIOMETRIC HANDLER (UNCHANGED)
  Future handleBiometric() async {

    setState(() => status = "Touch fingerprint sensor on screen");

    await Future.delayed(const Duration(milliseconds: 700));

    bool success = await BiometricService.authenticate();

    if(success){

      setState(() => status = "Login successful ✅");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );

    } else {

      setState(() => status = "Not recognized, try again");

      await Future.delayed(const Duration(seconds: 1));

      bool retry = await BiometricService.authenticate();

      if(retry){
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
        );
      }
    }
  }

  /// 🎨 BACKGROUND
  Widget background(){
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0A0A12),
            Color(0xFF141427),
            Color(0xFF1E1B3A),
          ],
        ),
      ),
    );
  }

  /// 🎨 GLASS CARD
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

  @override
  Widget build(BuildContext context){

    return Scaffold(
      body: Stack(
        children: [

          background(),

          Center(
            child: SingleChildScrollView(
              child: Column(
                children: [

                  /// 🔥 BIOMETRIC UI
                  GestureDetector(
                    onTap: handleBiometric,
                    child: Column(
                      children: [

                        AnimatedContainer(
                          duration: const Duration(milliseconds: 800),
                          padding: const EdgeInsets.all(25),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.deepPurple.withOpacity(0.8),
                                blurRadius: 60,
                                spreadRadius: 8,
                              )
                            ],
                          ),
                          child: const Icon(
                            Icons.fingerprint,
                            color: Colors.white,
                            size: 65,
                          ),
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          "Tap to scan fingerprint",
                          style: TextStyle(color: Colors.white70),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    "Secure Login",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  /// STATUS
                  if(status.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        status,
                        style: const TextStyle(
                          color: Colors.orangeAccent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                  const SizedBox(height: 25),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: glassCard(
                      child: Column(
                        children: [

                          /// 🔥 UPDATED INPUT
                          TextField(
                            controller: identifier,
                            keyboardType: TextInputType.text,
                            onChanged: onMobileChanged,
                            style: const TextStyle(color: Colors.white),
                            decoration: _inputDecoration("Mobile / Username", Icons.person),
                          ),

                          const SizedBox(height: 20),

                          /// OTP FIELD
                          if(otpSent)
                            TextField(
                              controller: otp,
                              keyboardType: TextInputType.number,
                              onChanged: onOtpChanged,
                              style: const TextStyle(color: Colors.white),
                              decoration: _inputDecoration("Enter OTP", Icons.lock),
                            ),

                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextButton(
                    onPressed: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignupScreen()),
                      );
                    },
                    child: const Text(
                      "Create Account",
                      style: TextStyle(color: Colors.white54),
                    ),
                  )

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon){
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
    );
  }
}