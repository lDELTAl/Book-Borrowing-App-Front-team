class User {
  final int id;
  final String name;
  final String phoneOrEmail;
  final String role;

  User({
    required this.id,
    required this.name,
    required this.phoneOrEmail,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: _asInt(json['id']),
        name: (json['name'] ?? '').toString(),
        phoneOrEmail:
            (json['phone_or_email'] ?? json['phone'] ?? json['email'] ?? '')
                .toString(),
        role: (json['role'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone_or_email': phoneOrEmail,
        'role': role,
      };

  static int _asInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
