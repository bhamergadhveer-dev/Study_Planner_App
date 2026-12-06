import 'package:flutter/material.dart';
import '../app_colors.dart';

// SCREEN 1: SPLASH SCREEN
// Automatically opens the Login screen after 2 seconds.
// The user can also tap anywhere to continue.

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool hasNavigated = false;

  void continueToLogin() {
    if (hasNavigated || !mounted) return;
    hasNavigated = true;
    Navigator.pushReplacementNamed(context, "/login");
  }

  @override
  void initState() {
    super.initState();

    // Wait for 2 seconds, then open Login screen.
    Future.delayed(Duration(seconds: 2), () {
      continueToLogin();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: InkWell(
        // Open Login screen when the user taps anywhere.
        onTap: continueToLogin,

        child: Container(
          width: double.infinity,
          height: double.infinity,

          // Green gradient background.
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),

          // Stack places the logo in the center and dots at the bottom.
          child: Stack(
            children: [
              // Center logo and app name.
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo box.
                    Container(
                      width: 92,
                      height: 92,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(23),
                        border: Border.all(color: Colors.white54, width: 1),
                      ),
                      child: Text(
                        "S",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),

                    SizedBox(height: 23),

                    // App name.
                    Text(
                      "StudyPlan",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),

                    SizedBox(height: 8),

                    // App tagline.
                    Text(
                      "Plan smarter. Study better.",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),

              // Three decorative dots at the bottom.
              Positioned(
                bottom: 45,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 29,
                      height: 7,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),

                    SizedBox(width: 8),

                    Container(
                      width: 9,
                      height: 7,
                      decoration: BoxDecoration(
                        color: Colors.white54,
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),

                    SizedBox(width: 8),

                    Container(
                      width: 9,
                      height: 7,
                      decoration: BoxDecoration(
                        color: Colors.white54,
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
