import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../services/notification_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeApp();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _animationController,
            curve:
            const Interval(0.0, 0.6, curve: Curves.easeIn),
          ),
        );
    _scaleAnimation =
        Tween<double>(begin: 0.5, end: 1.0).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.0, 0.6,
                curve: Curves.elasticOut),
          ),
        );
    _animationController.forward();
  }

  Future<void> _initializeApp() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    final authViewModel =
    Provider.of<AuthViewModel>(context, listen: false);
    final currentFirebaseUser =
        authViewModel.authService.currentFirebaseUser;

    if (currentFirebaseUser != null) {
      try {
        final user = await authViewModel.authService
            .getUserById(currentFirebaseUser.uid);
        if (user != null && user.isActive) {
          authViewModel.setCurrentUser(user);
          // Subscribe to notifications
          await NotificationService.subscribeToOrg(
              user.organizationId);
          if (!mounted) return;
          _navigateBasedOnRole(authViewModel);
          return;
        }
      } catch (e) {
        debugPrint('Auto-login error: $e');
      }
    }

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _navigateBasedOnRole(AuthViewModel authViewModel) {
    final user = authViewModel.currentUser;
    if (user == null) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }
    switch (user.role.toShortString()) {
      case 'superAdmin':
      case 'admin':
        Navigator.pushReplacementNamed(
            context, '/admin-dashboard');
        break;
      case 'manager':
        Navigator.pushReplacementNamed(
            context, '/manager-dashboard');
        break;
      case 'agent':
        Navigator.pushReplacementNamed(
            context, '/agent-dashboard');
        break;
      case 'customer':
        Navigator.pushReplacementNamed(
            context, '/customer-dashboard');
        break;
      default:
        Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color:
                            Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        size: 70,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      AppStrings.appName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.appTagline,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 80),
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        color: Colors.white.withOpacity(0.8),
                        strokeWidth: 2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Initializing...',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}