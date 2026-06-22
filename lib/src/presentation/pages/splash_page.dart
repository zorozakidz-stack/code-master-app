import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../services/ad_service.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // Preload critical services during splash
    unawaited(AdService.instance.initialize());
    unawaited(precacheImages());

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final bool isFirstTime = prefs.getBool('is_first_time') ?? true;
    final bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;

    if (isFirstTime) {
      await prefs.setString('install_date', DateTime.now().toIso8601String());
      context.go('/onboarding');
    } else if (isLoggedIn) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  Future<void> precacheImages() async {
    try {
      for (final asset in [
        'assets/images/shop_banner.png',
        'assets/images/games_banner.png',
        'assets/images/ebooks_banner.png',
        'assets/images/podcasts_banner.png',
        'assets/images/news_banner.png',
        'assets/images/jobs_banner.png',
      ]) {
        await precacheImage(AssetImage(asset), context);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppTheme.darkBgGradient, // Mission 6
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentGold.withValues(alpha: 0.2),
                          blurRadius: 60,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Remix.code_box_fill,
                      size: 120,
                      color: AppTheme.accentGold,
                    ),
                  ).animate()
                   .scale(duration: 800.ms, curve: Curves.easeOutBack)
                   .animate(onPlay: (controller) => controller.repeat())
                   .shimmer(delay: 2.seconds, duration: 2.seconds),
                  
                  const SizedBox(height: 24),
                  
                  const Text(
                    'Code Master',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
                ],
              ),
            ),
            
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Center(
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentGold),
                ).animate().fadeIn(delay: 1.seconds),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
