import 'package:flutter/material.dart';
import ' core/theme/app_theme.dart';
import ' core/routing/app_router.dart';
import ' core/storage/token_storage.dart';
import ' features/authentication/login&register/screens/session_gate.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.tokenStorage});

  final TokenStorage? tokenStorage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: SessionGate(tokenStorage: tokenStorage),
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
/////////////مرحلييييييي////////