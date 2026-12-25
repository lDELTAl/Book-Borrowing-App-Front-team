import 'package:flutter/material.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/routing/app_router.dart';
import '../widgets/admin_shell.dart';

class AdminProfilePage extends StatelessWidget {
  const AdminProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminShell(
        selectedIndex: 2,
        child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Admin Profile',
                              style: TextStyle(
                                  fontSize: 27,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary)),
                          const SizedBox(height: 6),
                          const Text('Library manager account information.',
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
                              child: const Column(children: [
                                CircleAvatar(
                                    radius: 44,
                                    backgroundColor: AppColors.accent,
                                    child: Icon(
                                        Icons.admin_panel_settings_outlined,
                                        color: AppColors.primary,
                                        size: 46)),
                                SizedBox(height: 14),
                                Text('Library Manager',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold)),
                                SizedBox(height: 5),
                                Text('Damascus University Library',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 14))
                              ])),
                          const SizedBox(height: 26),
                          const Text('Account information',
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          _infoTile(
                              Icons.person_outline, 'Name', 'Library Manager'),
                          _infoTile(
                              Icons.email_outlined, 'Email', 'Not connected'),
                          _infoTile(Icons.badge_outlined, 'Account type',
                              'Administrator / Owner'),
                          const SizedBox(height: 20),
                          SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                  onPressed: () => AppRouter.replaceAndClear(
                                      context, AppRouter.login),
                                  icon: const Icon(Icons.logout),
                                  label: const Text('Log out'),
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
            Text(title,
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
