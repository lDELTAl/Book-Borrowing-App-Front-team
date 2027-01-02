import 'package:flutter/material.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/constants/app_strings.dart';
import '../../../ core/routing/app_router.dart';
import '../../../ core/storage/token_storage.dart';
import '../../authentication/login&register/models/user.dart';
import '../../authentication/login&register/ services/auth_service.dart';
import '../../authentication/login&register/ services/auth_session_store.dart';
import '../widgets/admin_shell.dart';

class AdminProfilePage extends StatelessWidget {
  const AdminProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminShell(
        selectedIndex: 3,
        child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppText('Admin Profile',
                              style: TextStyle(
                                  fontSize: 27,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary)),
                          const SizedBox(height: 6),
                          const AppText('Library manager account information.',
                              style: TextStyle(color: AppColors.textSecondary)),
                          const SizedBox(height: 24),
                          Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.18),
                                        blurRadius: 14,
                                        offset: const Offset(0, 6))
                                  ]),
                              child: Column(children: [
                                const CircleAvatar(
                                    radius: 44,
                                    backgroundColor: AppColors.accent,
                                    child: Icon(
                                        Icons.admin_panel_settings_outlined,
                                        color: AppColors.primary,
                                        size: 46)),
                                const SizedBox(height: 14),
                                ValueListenableBuilder<User?>(
                                    valueListenable:
                                        AuthSessionStore.instance.userNotifier,
                                    builder: (context, user, _) => Text(
                                        user?.name.isNotEmpty == true
                                            ? user!.name
                                            : AppStrings.translateCurrent(
                                                'Library Manager'),
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold))),
                                const SizedBox(height: 5),
                                const AppText('Damascus University Library',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 14))
                              ])),
                          const SizedBox(height: 26),
                          const AppText('Account information',
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<User?>(
                              valueListenable:
                                  AuthSessionStore.instance.userNotifier,
                              builder: (context, user, _) => _infoTile(
                                  Icons.person_outline,
                                  'Name',
                                  user?.name.isNotEmpty == true
                                      ? user!.name
                                      : AppStrings.translateCurrent(
                                          'Not available'))),
                          ValueListenableBuilder<User?>(
                              valueListenable:
                                  AuthSessionStore.instance.userNotifier,
                              builder: (context, user, _) => _infoTile(
                                  Icons.phone_outlined,
                                  'Phone or email',
                                  user?.phoneOrEmail.isNotEmpty == true
                                      ? user!.phoneOrEmail
                                      : AppStrings.translateCurrent(
                                          'Not available'))),
                          ValueListenableBuilder<User?>(
                              valueListenable:
                                  AuthSessionStore.instance.userNotifier,
                              builder: (context, user, _) => _infoTile(
                                  Icons.badge_outlined,
                                  'Account type',
                                  user?.role == 'admin'
                                      ? AppStrings.translateCurrent(
                                          'Administrator / Owner')
                                      : AppStrings.translateCurrent('Reader'))),
                          const SizedBox(height: 12),
                          Container(
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: const Color(0xFFE8DCD5)),
                              ),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: AppColors.background,
                                  child: Icon(Icons.translate,
                                      color: AppColors.secondary),
                                ),
                                title: const AppText('Language & direction'),
                                subtitle: const AppText('English / العربية'),
                                trailing:
                                    const Icon(Icons.chevron_right_rounded),
                                onTap: () {
                                  AppRouter.push(
                                      context, AppRouter.languageSettings);
                                },
                              )),
                          const SizedBox(height: 20),
                          SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                  onPressed: () => _logout(context),
                                  icon: const Icon(Icons.logout),
                                  label: const AppText('Log out'),
                                  style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.error,
                                      side: const BorderSide(
                                          color: AppColors.error),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14))))),
                        ])))));
  }

  Future<void> _logout(BuildContext context) async {
    final service = AuthService.fromConfiguration();
    try {
      if (service != null) await service.logout();
    } catch (_) {
      // Always clear local credentials even if the server cannot be reached.
    } finally {
      service?.close();
      AuthSessionStore.instance.clear();
      await TokenStorage().clearToken();
      if (context.mounted) {
        AppRouter.replaceAndClear(context, AppRouter.login);
      }
    }
  }

  Widget _infoTile(IconData icon, String title, String value) {
    return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
            color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  shape: BoxShape.circle),
              child: Icon(icon, color: AppColors.secondary, size: 21)),
          const SizedBox(width: 13),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppText(title,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 3),
            Text(value,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600))
          ])
        ]));
  }
}
