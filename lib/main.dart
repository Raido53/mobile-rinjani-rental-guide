import 'package:flutter/material.dart';

import 'app.dart';
import 'data/auth_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(RinjaniApp(authRepository: AuthRepository()));
}
