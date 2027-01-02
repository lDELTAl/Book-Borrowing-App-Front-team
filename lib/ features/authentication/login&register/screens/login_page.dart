import 'package:flutter/material.dart';
import '../../../../ core/constants/app_colors.dart';
import '../../../../ core/constants/app_strings.dart';
import '../../../../ core/routing/app_router.dart';
import '../../../../shared/services/app_locale_controller.dart';
import '../../../../shared/widgets/app_text.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.menu_book_rounded,
                    size: 150,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 35),
                  const AppText(
                    'Welcome',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const AppText(
                    'Borrow Books Easily',
                    style: TextStyle(
                      fontSize: 19,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 65),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: () {
                        AppRouter.push(context, AppRouter.userLogin);
                      },
                      child: const AppText('Login'),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: OutlinedButton(
                      onPressed: () {
                        AppRouter.push(context, AppRouter.register);
                      },
                      child: const AppText('Create Account'),
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              top: 4,
              end: 8,
              child: PopupMenuButton<String>(
                tooltip: AppStrings.translateCurrent('Select language'),
                icon: const Icon(Icons.language, color: AppColors.primary),
                onSelected: (languageCode) =>
                    AppLocaleScope.of(context).setLanguage(languageCode),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'ar',
                    child: Text(
                      'العربية',
                      style: TextStyle(
                        fontWeight:
                            Localizations.localeOf(context).languageCode == 'ar'
                                ? FontWeight.bold
                                : FontWeight.normal,
                      ),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'en',
                    child: Text(
                      'English',
                      style: TextStyle(
                        fontWeight:
                            Localizations.localeOf(context).languageCode == 'en'
                                ? FontWeight.bold
                                : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
