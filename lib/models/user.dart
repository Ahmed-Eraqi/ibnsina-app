/// Matches backend Application.DTOs.UserDto:
/// { id, fullName, email, role, createdAt, phone, address }.
class User {
  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.createdAt,
    this.phone,
    this.address,
  });

  final int id;
  final String fullName;
  final String email;
  final String role;
  final DateTime createdAt;
  final String? phone;
  final String? address;

  bool get isAdmin => role == 'Admin';

  factory User.fromJson(Map<String, dynamic> json) {
    final createdAtRaw = json['createdAt'] as String?;

    return User(
      id: (json['id'] as num).toInt(),
      fullName: (json['fullName'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: (json['role'] as String?) ?? 'User',
      createdAt: createdAtRaw != null
          ? DateTime.parse(createdAtRaw)
          : DateTime.now().toUtc(),
      phone: json['phone'] as String?,
      address: json['address'] as String?,
    );
  }
}
