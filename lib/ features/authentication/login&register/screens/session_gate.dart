import 'package:flutter/material.dart';

import '../../../../ core/constants/app_colors.dart';
import '../../../../ core/ network/api_client.dart';
import '../../../../ core/routing/app_router.dart';
import '../../../../ core/storage/token_storage.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../ core/constants/app_strings.dart';
import '../ services/auth_service.dart';
import '../ services/auth_session_store.dart';

class SessionGate extends StatefulWidget {
  const SessionGate({super.key, this.tokenStorage});

  final TokenStorage? tokenStorage;

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  late final TokenStorage _tokenStorage;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tokenStorage = widget.tokenStorage ?? TokenStorage();
    _restoreSession();
  }

  /// يستعيد الجلسة المحفوظة ويتحقق منها قبل توجيه المستخدم إلى صفحته.
  Future<void> _restoreSession() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      _openLogin();
      return;
    }

    final service = AuthService.fromConfiguration(tokenStorage: _tokenStorage);
    if (service == null) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = AppStrings.translateCurrent(
              'API address is not configured. Please try again later.');
        });
      }
      return;
    }

    try {
      final user = await service.currentUser();
      if (!mounted) return;
      AuthSessionStore.instance.setUser(user);
      AppRouter.replaceAndClear(
        context,
        user.role == 'admin' ? AppRouter.adminHome : AppRouter.userHome,
      );
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        await _clearSession();
        _openLogin();
      } else if (mounted) {
        setState(() {
          _loading = false;
          _error = error.message;
        });
      }
    } on FormatException catch (error) {
      await _clearSession();
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = AppStrings.translateCurrent(
              'Could not restore your session. Check your connection and retry :)');
        });
      }
    } finally {
      service.close();
    }
  }

  /// يمسح بيانات المستخدم والرمز المحلي عند انتهاء صلاحية الجلسة.
  Future<void> _clearSession() async {
    AuthSessionStore.instance.clear();
    await _tokenStorage.clearToken();
  }

  void _openLogin() {
    if (mounted) {
      AppRouter.replaceAndClear(context, AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: _loading
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    AppText('Checking your saved session...'),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(_error ??
                        AppStrings.translateCurrent(
                            'Could not restore your session.')),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _restoreSession,
                      icon: const Icon(Icons.refresh),
                      label: const AppText('Retry'),
                    ),
                    TextButton(
                      onPressed: _openLogin,
                      child: const AppText('Go to login'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
