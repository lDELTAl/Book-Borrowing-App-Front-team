import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../ core/constants/app_colors.dart';
import '../../../../ core/routing/app_router.dart';
import '../../../../shared/widgets/app_text.dart';

class LoadingPage extends StatefulWidget {
  final bool isAdmin;

  const LoadingPage({super.key, this.isAdmin = false});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;

      // Backend session validation will be called here later.
      AppRouter.replaceAndClear(
        context,
        widget.isAdmin ? AppRouter.adminHome : AppRouter.userHome,
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: AppColors.accent,
                size: 42,
              ),
            ),
            const SizedBox(height: 24),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(height: 18),
            const AppText(
              'Checking your account...',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
