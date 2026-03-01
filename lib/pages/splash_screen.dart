import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../widgets/kid_widgets.dart';
import '../providers/auth_provider.dart';

/// 🌟 Splash Screen — animated entrance with session check
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSessionAndNavigate();
  }

  Future<void> _checkSessionAndNavigate() async {
    // Wait for splash animation
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    // Check if user is already logged in
    final auth = context.read<AuthProvider>();
    await auth.checkSession();
    if (!mounted) return;

    if (auth.isLoggedIn) {
      // Route to role-specific dashboard
      Navigator.pushReplacementNamed(context, auth.currentUser!.dashboardRoute);
    } else {
      // Route to login screen
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🐣 Animated Mascot
                const EmotionBuddy(
                  emotion: 'excited',
                  size: 120,
                ),

                const SizedBox(height: 40),

                // 📛 App Name
                const Text(
                  'A.A.K.A.R',
                  style: TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 6,
                  ),
                ),

                const SizedBox(height: 16),

                // 📝 Subtitle
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(38),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'Learning Emotions Together 🌈',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                // ⏳ Loading indicator
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withAlpha(204),
                    ),
                    strokeWidth: 3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
