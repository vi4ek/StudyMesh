import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';

class StudyMeshApp extends StatelessWidget {
  const StudyMeshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Placeholder provider until AuthProvider, GroupProvider, and ChatProvider are added.
        Provider<Object?>.value(value: null),
      ],
      child: MaterialApp(
        title: 'StudyMesh',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashScreen(),
        },
      ),
    );
  }
}
