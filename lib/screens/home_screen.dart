import 'package:flutter/material.dart';
import '../services/session_service.dart';
import '../services/biometric_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A12),

      appBar: AppBar(
        title: const Text("Home"),
        backgroundColor: Colors.transparent,
      ),

      body: Center(
        child: ElevatedButton(
          onPressed: () async {

            bool ok = await BiometricService.authenticate();

            if(ok){
              await SessionService.logout();

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => LoginScreen(),
                ),
              );
            }
          },
          child: const Text("Logout"),
        ),
      ),
    );
  }
}