import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/constants/app_theme.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/complaint_viewmodel.dart';
import 'viewmodels/dashboard_viewmodel.dart';
import 'views/shared/splash_screen.dart';
import 'views/auth/login_screen.dart';
import 'views/auth/register_screen.dart';
import 'views/auth/forgot_password_screen.dart';
import 'views/admin/admin_dashboard_screen.dart';
import 'views/agent/agent_dashboard_screen.dart';
import 'views/agent/manager_dashboard_screen.dart';
import 'views/customer/customer_dashboard_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize notifications
  await NotificationService.initialize();

  runApp(const CMSApp());
}

class CMSApp extends StatelessWidget {
  const CMSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(
            create: (_) => ComplaintViewModel()),
        ChangeNotifierProvider(
            create: (_) => DashboardViewModel()),
      ],
      child: MaterialApp(
        title: 'CMS Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/forgot-password': (context) =>
          const ForgotPasswordScreen(),
          '/admin-dashboard': (context) =>
          const AdminDashboardScreen(),
          '/manager-dashboard': (context) =>
          const ManagerDashboardScreen(),
          '/agent-dashboard': (context) =>
          const AgentDashboardScreen(),
          '/customer-dashboard': (context) =>
          const CustomerDashboardScreen(),
        },
      ),
    );
  }
}