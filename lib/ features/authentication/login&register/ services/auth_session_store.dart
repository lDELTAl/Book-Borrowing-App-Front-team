import 'package:flutter/foundation.dart';

import '../models/user.dart';

/// In-memory profile for the account authenticated in the current app session.
class AuthSessionStore {
  AuthSessionStore._();

  static final AuthSessionStore instance = AuthSessionStore._();

  final ValueNotifier<User?> userNotifier = ValueNotifier<User?>(null);

  User? get currentUser => userNotifier.value;

  void setUser(User user) {
    userNotifier.value = user;
  }

  void clear() {
    userNotifier.value = null;
  }
}
