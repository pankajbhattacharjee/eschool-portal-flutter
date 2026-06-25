import 'dart:async';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';
import 'student_dash.dart';
import 'teacher_dash.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();

    // Smoothly fade-in shortly after screen loads
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      setState(() => _opacity = 1.0);
    });

    // Hold for exactly 2 seconds, then transition to the right screen.
    Timer(const Duration(seconds: 2), () async {
      final appUser = await AuthService().currentAppUser().catchError(
        (_) => null,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) {
            if (appUser == null) {
              return const MockLoginScreen();
            }

            return appUser.isTeacher
                ? const MockTeacherDashboard()
                : const MockStudentDashboard();
          },
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedOpacity(
        opacity: _opacity,
        duration: const Duration(milliseconds: 800),
        child: SizedBox.expand(
          child: Image.asset(
            'lib/assets/school_logo.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(
                  Icons.school_rounded,
                  size: 120,
                  color: Color(0xFF1B5E20),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

