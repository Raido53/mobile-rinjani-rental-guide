import 'package:flutter/material.dart';

import 'config/app_theme.dart';
import 'screens/auth/splash_check_screen.dart';
import 'services/auth_repository.dart';

class RinjaniApp extends StatelessWidget {
  const RinjaniApp({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rinjani Rental',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SplashCheckScreen(authRepository: authRepository),
    );
  }
}
