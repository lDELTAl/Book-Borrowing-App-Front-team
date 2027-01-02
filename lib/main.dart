import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import ' core/routing/app_router.dart';
import ' core/storage/token_storage.dart';
import ' core/theme/app_theme.dart';
import ' features/authentication/login&register/screens/session_gate.dart';
import 'shared/services/app_locale_controller.dart';

/// يهيئ التخزين ويحمّل اللغة المحفوظة قبل رسم أول شاشة.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final tokenStorage = TokenStorage();
  final localeController = AppLocaleController(tokenStorage: tokenStorage);
  await localeController.load();
  runApp(
    MyApp(
      tokenStorage: tokenStorage,
      localeController: localeController,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.tokenStorage, this.localeController});

  final TokenStorage? tokenStorage;
  final AppLocaleController? localeController;

  static final _defaultLocaleController = AppLocaleController();

  @override
  Widget build(BuildContext context) {
    final activeLocaleController = localeController ?? _defaultLocaleController;

    return AppLocaleScope(
      controller: activeLocaleController,
      child: AnimatedBuilder(
        animation: activeLocaleController,
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: activeLocaleController.locale,
          supportedLocales: const [
            Locale('en'),
            Locale('ar'),
          ],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: SessionGate(tokenStorage: tokenStorage),
          onGenerateRoute: AppRouter.onGenerateRoute,
        ),
      ),
    );
  }
}
