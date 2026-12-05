class UserProfile {
  final String name;
  final String phoneOrEmail;

  const UserProfile({
    required this.name,
    required this.phoneOrEmail,
  });

  UserProfile copyWith({
    String? name,
    String? phoneOrEmail,
  }) {
    return UserProfile(
      name: name ?? this.name,
      phoneOrEmail: phoneOrEmail ?? this.phoneOrEmail,
    );
  }
}
