import 'package:flutter/material.dart';
import '../../../ core/constants/app_strings.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/routing/app_router.dart';

class AdminShell extends StatelessWidget {
  final int selectedIndex;
  final Widget child;

  const AdminShell({
    super.key,
    required this.selectedIndex,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 900;
          return Row(
            children: [
              _Sidebar(compact: compact, selectedIndex: selectedIndex),
              Expanded(
                child: Column(
                  children: [
                    _TopBar(compact: compact),
                    Expanded(child: child),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final bool compact;

  const _TopBar({required this.compact});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 30),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          const Icon(Icons.menu_book_rounded,
              color: AppColors.primary, size: 25),
          const SizedBox(width: 10),
          const AppText(
            'Library Manager',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => AppRouter.replace(context, AppRouter.adminProfile),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.account_circle_outlined,
                      color: AppColors.primary, size: 21),
                  SizedBox(width: 7),
                  AppText('Admin (Owner)',
                      style: TextStyle(color: AppColors.textPrimary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final bool compact;
  final int selectedIndex;

  const _Sidebar({required this.compact, required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 82 : 205,
      color: AppColors.surface.withValues(alpha: 0.9),
      padding:
          EdgeInsets.symmetric(horizontal: compact ? 10 : 16, vertical: 22),
      child: Column(
        children: [
          if (!compact)
            const Padding(
              padding: EdgeInsets.only(bottom: 28),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppText(
                  'ADMIN PANEL',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          _item(context, 0, Icons.inventory_2_outlined, 'Books & Stock',
              AppRouter.adminHome),
          const SizedBox(height: 8),
          _item(context, 1, Icons.receipt_long_outlined, 'Borrow Orders',
              AppRouter.adminOrders),
          const SizedBox(height: 8),
          _item(context, 2, Icons.analytics_outlined, 'Reports',
              AppRouter.adminReports),
          const Spacer(),
          _item(context, 3, Icons.person_outline, 'Profile',
              AppRouter.adminProfile),
          const SizedBox(height: 8),
          _item(context, 4, Icons.logout, 'Log out', AppRouter.login,
              logout: true),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    int index,
    IconData icon,
    String label,
    String route, {
    bool logout = false,
  }) {
    final active = selectedIndex == index;
    return Tooltip(
      message: compact ? AppStrings.translateCurrent(label) : '',
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => AppRouter.replaceAndClear(context, route),
        child: Container(
          width: double.infinity,
          padding:
              EdgeInsets.symmetric(horizontal: compact ? 12 : 13, vertical: 12),
          decoration: BoxDecoration(
            color: active ? AppColors.secondary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment:
                compact ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Icon(icon,
                  size: 20,
                  color: active
                      ? Colors.white
                      : (logout ? AppColors.error : AppColors.textPrimary)),
              if (!compact) ...[
                const SizedBox(width: 10),
                Flexible(
                  child: AppText(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: active
                          ? Colors.white
                          : (logout ? AppColors.error : AppColors.textPrimary),
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
