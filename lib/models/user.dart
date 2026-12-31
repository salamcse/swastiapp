class User {
  final int id;
  final String name;
  final String email;
  final List<String> roles;
  final bool isAdminStaff;
  final bool isProvider;
  final bool isDoctor;
  final bool isNurse;
  final bool twoFactorEnabled;
  final String? emailVerifiedAt;
  final String? createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.roles,
    required this.isAdminStaff,
    required this.isProvider,
    this.isDoctor = false,
    this.isNurse = false,
    required this.twoFactorEnabled,
    this.emailVerifiedAt,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
        roles: (json['roles'] as List? ?? []).map((e) => e.toString()).toList(),
        isAdminStaff: json['is_admin_staff'] as bool? ?? false,
        isProvider: json['is_provider'] as bool? ?? false,
        isDoctor: json['is_doctor'] as bool? ?? false,
        isNurse: json['is_nurse'] as bool? ?? false,
        twoFactorEnabled: json['two_factor_enabled'] as bool? ?? false,
        emailVerifiedAt: json['email_verified_at'] as String?,
        createdAt: json['created_at'] as String?,
      );

  bool hasAnyRole(List<String> allowed) => roles.any(allowed.contains);
}
