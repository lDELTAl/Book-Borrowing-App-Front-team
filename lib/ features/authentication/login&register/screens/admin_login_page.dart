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

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final formKey = GlobalKey<FormState>();
  final phoneOrEmailController = TextEditingController();
  final passwordController = TextEditingController();

  final _tokenStorage = TokenStorage();
  ApiClient? _apiClient;
  AuthService? _authService;
  bool _isSubmitting = false;
  String? _errorMessage;
  bool isPasswordVisible = false;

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
    phoneOrEmailController.dispose();
    passwordController.dispose();
    _apiClient?.close();
    super.dispose();
  }

  Future<void> _submitLogin() async {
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
      final session = await authService.login(
        identifier: identifier,
        password: passwordController.text,
        identifierType: identifier.contains('@')
            ? LoginIdentifierType.email
            : LoginIdentifierType.phone,
        accountType: AuthAccountType.administrator,
      );

      if (!mounted) return;
      if (session.user.role != 'admin') {
        setState(() => _errorMessage = AppStrings.translateCurrent(
            'This account is not an administrator.'));
        return;
      }
      AuthSessionStore.instance.setUser(session.user);
      AppRouter.replaceAndClear(context, AppRouter.adminHome);
    } on ApiException catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = AppStrings.translateAuthError(
            error.message,
            statusCode: error.statusCode,
          ),
        );
      }
    } on FormatException catch (error) {
      if (mounted) {
        setState(
            () => _errorMessage = AppStrings.translateAuthError(error.message));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage =
            AppStrings.translateCurrent('Login failed. Please try again.'));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 16),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                const SizedBox(height: 12),

                const Icon(
                  Icons.menu_book_rounded,
                  size: 84,
                  color: AppColors.primary,
                ),

                const SizedBox(height: 18),

                const AppText(
                  'Admin Login',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 24),

                // User / Admin Switch
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(30),
                          onTap: () {
                            AppRouter.replace(context, AppRouter.userLogin);
                          },
                          child: const Center(
                            child: AppText('User'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Center(
                            child: AppText(
                              'Admin',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Phone or Email
                TextFormField(
                  controller: phoneOrEmailController,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    labelText:
                        AppStrings.translateCurrent('Phone Number or Email'),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    prefixIcon: const Icon(Icons.person),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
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

                const SizedBox(height: 18),

                // Password
                TextFormField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: InputDecoration(
                    labelText: AppStrings.translateCurrent('Password'),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    prefixIcon: const Icon(Icons.lock),
                    filled: true,
                    fillColor: Colors.white,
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppStrings.translateCurrent(
                          'Please enter your password');
                    }

                    if (value.length < 8) {
                      return AppStrings.translateCurrent(
                          'Password must be at least 8 characters');
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 28),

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
                    onPressed: _isSubmitting ? null : _submitLogin,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const AppText('Login'),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
