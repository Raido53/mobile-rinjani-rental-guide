/// Model pengguna yang dikirim bersama token dari endpoint login.
///
/// TODO: Sambungkan ke endpoint Anggota A — sesuaikan nama field JSON
/// (`id`, `name`, `email`, `role`) dengan kontrak final.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.role,
  });

  final int id;
  final String name;
  final String email;
  final String? role;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? (json['name'] as String).trim()
          : 'Pengguna',
      email: (json['email'] as String?)?.trim() ?? '',
      role: json['role'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
      };
}
