import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

class UserSession {
  UserSession._();

  static final UserSession instance = UserSession._();

  final ValueNotifier<UserProfile?> profile = ValueNotifier<UserProfile?>(null);

  void setProfile(UserProfile newProfile) {
    profile.value = newProfile;
  }

  void updateProfile({
    required String name,
    required String phoneOrEmail,
  }) {
    profile.value = UserProfile(
      name: name,
      phoneOrEmail: phoneOrEmail,
    );
  }

  void clear() {
    profile.value = null;
  }
}
