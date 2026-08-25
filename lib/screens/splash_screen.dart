import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../router/app_router.dart';
import '../utils/constant.dart';
import '../widgets/hippo_logo.dart';

/// Full-screen vibrant purple splash screen for Hippo app.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    // Configure system status bar (dark charcoal top) and minimal navigation bar
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF1F2937), // Dark charcoal status bar
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF1F2937), // Minimal bottom bar
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    // Auto navigate after 2.5 seconds
    _navigationTimer = Timer(const Duration(milliseconds: 4500), () {
      if (mounted) {
        if (AppRouter.isLoggedIn) {
          context.go('/dashboard');
        } else {
          context.go('/login');
        }
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const vibrantPurple = Color(0xFF6D28D9);

    return Scaffold(
      backgroundColor: vibrantPurple,
      body: SafeArea(
        child: Stack(
          children: [
            // Center content: Logo, Title, and Tagline
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // White circular container with hippo head & pill icons
                  const HippoLogo(circleSize: 140.0),
                  const SizedBox(height: 28),

                  // Large bold white sans-serif app title
                  Text(
                    AppConstants.APP_NAME,
                    style: GoogleFonts.poppins(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Smaller white non-bold sans-serif tagline
                  Text(
                    AppConstants.APP_TAGLINE,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                      color: Colors.white.withValues(alpha: 0.9),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),

            // Bottom center loading indicator
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 48.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        strokeWidth: 3.0,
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
