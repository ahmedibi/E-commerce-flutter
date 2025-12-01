// splash_screen.dart
import 'package:ecommerce/pages/welcome_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/wishlist_cubit.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';
import '../root_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  void _navigateNext() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    
    final settingsCubit = context.read<SettingsCubit>();
    final authCubit = context.read<AuthCubit>();

    if (settingsCubit.state.seenWelcome) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomePage()),
      );

      // التحقق من Onboarding أولاً
    } else if (settingsCubit.state.seenOnboarding) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    } else if (!authCubit.state.isAuthenticated) {
      // إذا لم يكن المستخدم مسجل دخول، اذهب إلى LoginScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else {
      // المستخدم مسجل دخول، اذهب إلى Home
      // ربط Cart و Wishlist بالمستخدم قبل الانتقال
      final userId = authCubit.state.user?['id'] as String?;
      if (userId != null) {
        context.read<CartCubit>().setUserId(userId);
        context.read<WishlistCubit>().setUserId(userId);
      }
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RootScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.shopping_bag, size: 80, color: Colors.blue),
            SizedBox(height: 20),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

