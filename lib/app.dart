import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'core/theme.dart';
import 'models/group.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/group_provider.dart';
import 'screens/chat_screen.dart';
import 'screens/create_group_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/group_info_screen.dart';
import 'screens/home_screen.dart';
import 'screens/join_group_screen.dart';
import 'screens/login_screen.dart';
import 'screens/permissions_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';

class StudyMeshApp extends StatelessWidget {
  const StudyMeshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, GroupProvider>(
          create: (_) => GroupProvider(),
          update: (_, auth, groupProvider) {
            final provider = groupProvider ?? GroupProvider();
            provider.bindUser(auth.user?.uid);
            return provider;
          },
        ),
        ChangeNotifierProvider<ChatProvider>(
          create: (_) => ChatProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'StudyMesh',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashScreen(),
          AppRoutes.welcome: (_) => const WelcomeScreen(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.signup: (_) => const SignupScreen(),
          AppRoutes.home: (_) => const HomeScreen(),
          AppRoutes.createGroup: (_) => const CreateGroupScreen(),
          AppRoutes.joinGroup: (_) => const JoinGroupScreen(),
          AppRoutes.permissions: (_) => const PermissionsScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.forgotPassword) {
            final initialEmail = (settings.arguments as String?) ?? '';
            return MaterialPageRoute(
              builder: (_) => ForgotPasswordScreen(initialEmail: initialEmail),
            );
          }
          if (settings.name == AppRoutes.groupInfo) {
            final group = settings.arguments as Group;
            return MaterialPageRoute(
              builder: (_) => GroupInfoScreen(group: group),
            );
          }
          if (settings.name == AppRoutes.chat) {
            final group = settings.arguments as Group;
            return MaterialPageRoute(
              builder: (_) => ChatScreen(group: group),
            );
          }
          return null;
        },
      ),
    );
  }
}
