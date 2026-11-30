/// Role pengguna dari API Laravel Sanctum.
/// Setiap role punya dashboard sendiri; tidak ada role yang boleh
/// membuka dashboard role lain.
enum UserRole {
  customer(
    storageValue: 'customer',
    label: 'Customer',
    dashboardTitle: 'Akun Customer',
  ),
  admin(
    storageValue: 'admin',
    label: 'Admin',
    dashboardTitle: 'Dashboard Admin',
  ),
  rental(
    storageValue: 'rental',
    label: 'Rental',
    dashboardTitle: 'Mitra Rental',
  ),
  guide(
    storageValue: 'guide',
    label: 'Guide',
    dashboardTitle: 'Pemandu / Guide',
  );

  const UserRole({
    required this.storageValue,
    required this.label,
    required this.dashboardTitle,
  });

  /// Nilai yang disimpan di secure storage dan dikirim server.
  final String storageValue;

  /// Label pendek untuk chip / tombol.
  final String label;

  /// Judul dashboard + teks role badge di header.
  final String dashboardTitle;

  /// Normalisasi input server: trim + lowercase, toleran terhadap variasi.
  static UserRole? parse(String? value) {
    if (value == null) return null;
    final normalized = value.trim().toLowerCase();
    for (final role in UserRole.values) {
      if (role.storageValue == normalized) return role;
    }
    return null;
  }
}

/// Profil pengguna yang dikirim bersama token dari endpoint login.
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

  /// Null bila server belum mengirim role yang dikenali.
  /// Kondisi ini ditangani [RoleRouter] dengan halaman 403, bukan default ke customer.
  final UserRole? role;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final rawName = (json['name'] as String?)?.trim();
    return AppUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: rawName != null && rawName.isNotEmpty ? rawName : 'Pengguna',
      email: (json['email'] as String?)?.trim() ?? '',
      role: UserRole.parse(json['role'] as String?) ??
          UserRole.parse(json['role_name'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role?.storageValue,
      };

  AppUser copyWith({UserRole? role}) => AppUser(
        id: id,
        name: name,
        email: email,
        role: role ?? this.role,
      );
}
