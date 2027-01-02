import 'package:flutter/material.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../ core/constants/app_strings.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/routing/app_router.dart';
import '../../../ core/storage/token_storage.dart';
import '../../authentication/login&register/models/user.dart';
import '../../authentication/login&register/ services/auth_service.dart';
import '../../authentication/login&register/ services/auth_session_store.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const AppText(
          'Profile',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 42,
                    backgroundColor: AppColors.accent,
                    child: Icon(
                      Icons.person,
                      color: AppColors.primary,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ValueListenableBuilder<User?>(
                    valueListenable: AuthSessionStore.instance.userNotifier,
                    builder: (context, user, _) => Text(
                      user?.name.isNotEmpty == true
                          ? user!.name
                          : AppStrings.translateCurrent('Library Member'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const AppText(
                    'Damascus University Library',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const AppText(
              'Personal information',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<User?>(
              valueListenable: AuthSessionStore.instance.userNotifier,
              builder: (context, user, _) => _infoTile(
                icon: Icons.person_outline,
                title: 'Name',
                value: user?.name.isNotEmpty == true
                    ? user!.name
                    : AppStrings.translateCurrent('Not available'),
              ),
            ),
            ValueListenableBuilder<User?>(
              valueListenable: AuthSessionStore.instance.userNotifier,
              builder: (context, user, _) => _infoTile(
                icon: Icons.phone_outlined,
                title: 'Phone or email',
                value: user?.phoneOrEmail.isNotEmpty == true
                    ? user!.phoneOrEmail
                    : AppStrings.translateCurrent('Not available'),
              ),
            ),
            ValueListenableBuilder<User?>(
              valueListenable: AuthSessionStore.instance.userNotifier,
              builder: (context, user, _) => _infoTile(
                icon: Icons.badge_outlined,
                title: 'Account type',
                value: AppStrings.translateCurrent(
                  user?.role == 'admin' ? 'Administrator / Owner' : 'Reader',
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8DCD5)),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.background,
                  child: Icon(Icons.translate, color: AppColors.secondary),
                ),
                title: const AppText('Language & direction'),
                subtitle: const AppText('English / العربية'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  AppRouter.push(context, AppRouter.languageSettings);
                },
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                label: const AppText('Log out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        onTap: (index) => _onNavigationTap(context, index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.background,
        selectedItemColor: const Color(0xFF537A6E),
        unselectedItemColor: const Color(0xFF2D3136),
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: AppStrings.translateCurrent('Home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.search),
            activeIcon: const Icon(Icons.search),
            label: AppStrings.translateCurrent('Explore'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.shopping_bag_outlined),
            activeIcon: const Icon(Icons.shopping_bag),
            label: AppStrings.translateCurrent('My Orders'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: AppStrings.translateCurrent('Profile'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite_outline),
            activeIcon: const Icon(Icons.favorite),
            label: AppStrings.translateCurrent('Favorites'),
          ),
        ],
      ),
    );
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

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.secondary, size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onNavigationTap(BuildContext context, int index) {
    if (index == 0 || index == 1) {
      AppRouter.replaceAndClear(context, AppRouter.userHome);
    } else if (index == 2) {
      AppRouter.replace(context, AppRouter.myOrders);
    } else if (index == 4) {
      AppRouter.replace(context, AppRouter.favorites);
    }
  }
}
