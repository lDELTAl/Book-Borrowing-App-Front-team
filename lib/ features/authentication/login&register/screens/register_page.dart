import 'package:flutter/material.dart';
import '../../../../ core/constants/app_colors.dart';
import '../../../../ core/ network/api_client.dart';
import '../../../../ core/ network/api_configuration.dart';
import '../../../../ core/routing/app_router.dart';
import '../../../../ core/storage/token_storage.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../ core/constants/app_strings.dart';
import '../ services/auth_service.dart';
import '../ services/auth_session_store.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneOrEmailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final _tokenStorage = TokenStorage();
  ApiClient? _apiClient;
  AuthService? _authService;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    final baseUri = ApiConfiguration.baseUri;
    if (baseUri != null) {
      _apiClient = ApiClient(
        baseUri: baseUri,
        tokenStorage: _tokenStorage,
      );
      _authService = AuthService(
        apiClient: _apiClient!,
        endpoints: ApiConfiguration.endpoints,
        tokenStorage: _tokenStorage,
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneOrEmailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    _apiClient?.close();
    super.dispose();
  }

  Future<void> _submitRegistration() async {
    if (_isSubmitting || !formKey.currentState!.validate()) return;

    final authService = _authService;
    if (authService == null) {
      setState(() => _errorMessage = ApiConfiguration.configurationError);
      return;
    }

    final identifier = phoneOrEmailController.text.trim();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final session = await authService.register(
        name: nameController.text,
        identifier: identifier,
        identifierType: identifier.contains('@')
            ? LoginIdentifierType.email
            : LoginIdentifierType.phone,
        password: passwordController.text,
        passwordConfirmation: confirmPasswordController.text,
      );

      if (!mounted) return;
      if (session.user.role != 'reader') {
        setState(() => _errorMessage = AppStrings.translateCurrent(
            'The API returned an unexpected account type.'));
        return;
      }
      AuthSessionStore.instance.setUser(session.user);
      AppRouter.replaceAndClear(context, AppRouter.userHome);
    } on ApiException catch (error) {
      if (mounted) setState(() => _errorMessage = _apiErrorMessage(error));
    } on FormatException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = AppStrings.translateCurrent(
            'Account creation failed. Please try again.'));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// يستخرج رسائل التحقق من تفاصيل Laravel، أو يستخدم رسالة الخطأ العامة.
  String _apiErrorMessage(ApiException error) {
    final details = error.details;
    if (details is Map) {
      final errors = details['errors'];
      if (errors is Map) {
        final messages = errors.values
            .map((value) => value is List ? value.firstOrNull : value)
            .whereType<String>()
            .where((message) => message.trim().isNotEmpty)
            .toList();
        if (messages.isNotEmpty) return messages.join('\n');
      }
    }
    return error.message;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(
          color: AppColors.primary,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  const Icon(
                    Icons.menu_book_rounded,
                    size: 100,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 25),
                  const AppText(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 30),
                  TextFormField(
                    controller: nameController,
                    decoration: inputDecoration(
                      'Full Name',
                      Icons.person,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return AppStrings.translateCurrent(
                            'Please enter your name');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: phoneOrEmailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: inputDecoration(
                      'Phone Number or Email',
                      Icons.person_outline,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return AppStrings.translateCurrent(
                            'Please enter your phone number or email');
                      }

                      String input = value.trim();

                      if (input.contains('@')) {
                        if (!RegExp(r'^[^@\s]+@gmail\.com$').hasMatch(input)) {
                          return AppStrings.translateCurrent(
                              'Email must end with @gmail.com');
                        }
                      } else {
                        if (!RegExp(r'^09[0-9]{8}$').hasMatch(input)) {
                          return AppStrings.translateCurrent(
                              'Phone number must start with 09 and contain 10 digits');
                        }
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: passwordController,
                    obscureText: !isPasswordVisible,
                    decoration: inputDecoration(
                      'Password',
                      Icons.lock,
                    ).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          isPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            isPasswordVisible = !isPasswordVisible;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.translateCurrent(
                            'Please enter a password');
                      }

                      if (value.length < 8) {
                        return AppStrings.translateCurrent(
                            'Password must be at least 8 characters');
                      }
                      if (value.length > 72) {
                        return AppStrings.translateCurrent(
                            'Password must not exceed 72 characters');
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: confirmPasswordController,
                    obscureText: !isConfirmPasswordVisible,
                    decoration: inputDecoration(
                      'Confirm Password',
                      Icons.lock_outline,
                    ).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          isConfirmPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            isConfirmPasswordVisible =
                                !isConfirmPasswordVisible;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.translateCurrent(
                            'Please confirm your password');
                      }

                      if (value != passwordController.text) {
                        return AppStrings.translateCurrent(
                            'Passwords do not match');
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 35),
                  if (_errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: AppText(
                        _errorMessage!,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitRegistration,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const AppText('Create Account'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: AppStrings.translateCurrent(label),
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    );
  }
}
