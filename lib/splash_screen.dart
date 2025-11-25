// splash_screen.dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'screens/task_list_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Splash duration 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      // Ensure navigation happens after first frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const TaskListScreen()),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Lottie.asset(
          'assets/logo.json',
          width: 220,
          height: 220,
          fit: BoxFit.contain,
          repeat: false,
        ),
      ),
    );
  }
}
