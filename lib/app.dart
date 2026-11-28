import 'package:flutter/material.dart';

import 'data/auth_repository.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class RinjaniApp extends StatelessWidget {
  const RinjaniApp({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rinjani Rental',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SplashScreen(authRepository: authRepository),
    );
  }
}
