import 'package:flutter/material.dart';
import '../../../ core/constants/app_colors.dart';
import '../../../ core/routing/app_router.dart';
import '../../../ shared/services/user_session.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController phoneOrEmailController;

  @override
  void initState() {
    super.initState();
    final profile = UserSession.instance.profile.value;
    nameController = TextEditingController(text: profile?.name ?? '');
    phoneOrEmailController =
        TextEditingController(text: profile?.phoneOrEmail ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneOrEmailController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!formKey.currentState!.validate()) return;

    UserSession.instance.updateProfile(
      name: nameController.text.trim(),
      phoneOrEmail: phoneOrEmailController.text.trim(),
    );
    AppRouter.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => AppRouter.pop(context),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 52,
                ),
              ),
              const SizedBox(height: 28),
              _buildField(
                controller: nameController,
                label: 'Full Name',
                icon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              _buildField(
                controller: phoneOrEmailController,
                label: 'Phone Number or Email',
                icon: Icons.contact_phone_outlined,
                keyboardType: TextInputType.text,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your phone number or email';
                  }
                  final input = value.trim();
                  if (input.contains('@')) {
                    if (!RegExp(r'^[^@\s]+@gmail\.com$').hasMatch(input)) {
                      return 'Email must end with @gmail.com';
                    }
                  } else if (!RegExp(r'^\d{10}$').hasMatch(input)) {
                    return 'Phone number must contain exactly 10 digits';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
