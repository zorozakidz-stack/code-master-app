import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          GoRouter.of(context).go('/home');
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message), 
              backgroundColor: AppTheme.errorRed,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
            ),
          );
        }
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: AppTheme.darkBgGradient,
          ),
          child: Stack(
            children: [
              // Mission 7: Background Motion
              Positioned(
                top: -100,
                right: -100,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.accentGold.withValues(alpha: 0.05),
                  ),
                ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                 .scale(duration: 5.seconds, begin: const Offset(1, 1), end: const Offset(1.5, 1.5))
                 .moveY(duration: 5.seconds, begin: 0, end: 50),
              ),
              
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24), // Mission 1
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(),
                      _buildLogo(),
                      const SizedBox(height: 32),
                      _buildWelcomeText(context),
                      const Spacer(),
                      _buildGoogleButton(context),
                      const SizedBox(height: 12),
                      _buildFacebookButton(context),
                      const SizedBox(height: 12),
                      _buildGuestButton(context),
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.2), width: 2),
        boxShadow: [
          BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.1), blurRadius: 40, spreadRadius: 10),
        ],
      ),
      child: const Icon(Remix.command_fill, size: 100, color: AppTheme.accentGold),
    ).animate().fadeIn(duration: 1.seconds).scale(delay: 200.ms, curve: Curves.easeOutBack)
     .animate(onPlay: (controller) => controller.repeat())
     .shimmer(delay: 3.seconds, duration: 2.seconds);
  }

  Widget _buildWelcomeText(BuildContext context) {
    return Column(
      children: [
        Text(
          'Code Master',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(letterSpacing: 2),
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
        const SizedBox(height: 12),
        Text(
          'رحلتك البرمجية تبدأ هنا',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70),
        ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
      ],
    );
  }

  Widget _buildGoogleButton(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading) {
          return const CircularProgressIndicator(color: AppTheme.accentGold);
        }
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => context.read<AuthBloc>().add(LoginWithGoogle()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Remix.google_fill, size: 24),
                const SizedBox(width: 12),
                const Text(
                  'تسجيل الدخول بحساب Google',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.5, end: 0, curve: Curves.easeOutCubic);
      },
    );
  }

  Widget _buildFacebookButton(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading) return const SizedBox(height: 52, child: Center(child: CircularProgressIndicator()));
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => context.read<AuthBloc>().add(LoginWithFacebook()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1877F2),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Remix.facebook_fill, size: 24),
                const SizedBox(width: 12),
                const Text(
                  'تسجيل الدخول بحساب Facebook',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 850.ms).slideY(begin: 0.5, end: 0, curve: Curves.easeOutCubic);
      },
    );
  }

  Widget _buildGuestButton(BuildContext context) {
    return TextButton(
      onPressed: () => context.go('/home'),
      style: TextButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: const Text(
        'المتابعة كضيف',
        style: TextStyle(
          color: Colors.white38,
          fontSize: 15,
          decoration: TextDecoration.underline,
        ),
      ),
    ).animate().fadeIn(delay: 1.seconds);
  }
}
