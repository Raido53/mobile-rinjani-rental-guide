# Rinjani Rental — Aplikasi Mobile (Kerangka 4 Role)

Saat ini aplikasi sudah mendukung **4 role** (`customer`, `admin`, `rental`, `guide`) dengan dashboard terpisah dan *route guard* 403. Data masih **simulasi/dummy** — belum terhubung ke REST API Laravel Sanctum milik **Anggota A**.

---

## Alur Aplikasi

```
SplashCheckScreen  →  baca token + role di secure storage
        │
        ├── belum ada sesi → LoginScreen
        │        └── sukses → RoleRouter → dashboard sesuai role
        │
        └── ada sesi → RoleRouter
                 ├── customer → CustomerHomeScreen   (terisolasi)
                 ├── admin    → AdminDashboardScreen
                 ├── rental   → RentalDashboardScreen
                 ├── guide    → GuideDashboardScreen
                 └── role tidak dikenal → ForbiddenScreen (403)
```

- `lib/config/role_router.dart` memetakan role ke dashboard dan menyediakan helper `goToHome`, `goToLogin`, `openForbidden`.
- Setiap layar dashboard memasang pengecekan role di `initState()`. Role yang tidak berhak langsung diarahkan ke `ForbiddenScreen`, yang memberi opsi kembali ke dashboard rolenya atau logout.
- `CustomerHomeScreen` **terisolasi**: hanya role `customer` yang bisa membukanya.
- Jika API membalas **403**, dashboard juga mengarahkan pengguna ke `ForbiddenScreen`.

---

## Simulasi Login 4 Role (Mode Demo)

Mode dummy aktif secara default (`USE_DUMMY_API=true`). Di layar login, pilih salah satu role pada bagian **SIMULASI LOGIN**, isi email apa pun yang valid, lalu gunakan sandi:

```
rinjani123
```

| Role | Dashboard tujuan | Fokus awal |
| --- | --- | --- |
| `customer` | Akun Customer | Ringkasan penyewaan, sewa alat, jadwal kembali |
| `admin` | Dashboard Admin | Verifikasi akun, kelola pengguna, laporan |
| `rental` | Mitra Rental | Stok alat, pengembalian, transaksi |
| `guide` | Pemandu / Guide | Jadwal trip, peserta, laporan perjalanan |

Saat API aktif, pilihan role di layar login tidak dipakai lagi — role diambil dari field `role` pada respons login server.

---

## Prasyarat

| Kebutuhan | Keterangan |
| --- | --- |
| **Flutter SDK** | Stable (teruji pada Flutter 3.50.1 / Dart 3.14.0) |
| **Dart** | Ikut terpasang bersama Flutter SDK |
| **Android Emulator / HP fisik** | Emulator Android Studio atau perangkat dengan USB debugging |
| **Koneksi internet** | Sekali saat `flutter pub get` |

```bash
flutter --version
flutter doctor
```

---

## Cara Menjalankan

```bash
git clone https://github.com/Raido53/mobile-rinjani-rental-guide.git
cd mobile-rinjani-rental-guide
flutter pub get
flutter devices
flutter run
```

Package utama: `http` (REST), `flutter_secure_storage` (token & role), `google_fonts` (Plus Jakarta Sans).

Jika lebih dari satu perangkat terdeteksi: `flutter run -d <device-id>`.

---

## Konfigurasi API

Semua pengaturan ada di **`lib/config/api_config.dart`**:

```dart
static const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000/api',
);

static const bool useDummyApi = bool.fromEnvironment(
  'USE_DUMMY_API',
  defaultValue: true,
);
```

- `10.0.2.2:8000` = `localhost` komputer bila diakses dari **emulator Android**.
- Untuk **HP fisik**, pakai IP LAN komputer, mis. `http://192.168.1.5:8000/api`.

Override tanpa mengubah kode:

```bash
# alamat API lain
flutter run --dart-define=API_BASE_URL=http://192.168.1.5:8000/api

# matikan mode dummy setelah kontrak API final tersedia
flutter run --dart-define=USE_DUMMY_API=false
```

Kontrak yang diasumsikan (menunggu konfirmasi Anggota A):

| Endpoint | Body / Header | Respons |
| --- | --- | --- |
| `POST /login` | `{ email, password, device_name }` | `{ token, user }` |
| `GET /me` | `Authorization: Bearer <token>` | `{ user }` atau objek user |
| `POST /logout` | `Authorization: Bearer <token>` | `204` / `{ message }` |

`user` minimal berisi `id`, `name`, `email`, dan `role` (`customer` / `admin` / `rental` / `guide`). Bagian yang perlu disesuaikan ditandai `// TODO: Sambungkan ke endpoint Anggota A`.

---

## Struktur Folder

```
lib/
├── config/
│   ├── api_config.dart         # Base URL, mode dummy, konstanta endpoint
│   ├── app_theme.dart          # Palet 60-30-10, tipografi, gaya komponen mobile
│   └── role_router.dart        # Routing + route guard 4 role
├── core/                       # Durasi/kurva animasi & transisi halaman
├── models/                     # AppUser (+ enum UserRole), AuthSession
├── services/
│   ├── api_service.dart        # HTTP helper, Bearer token, debug logging
│   ├── auth_repository.dart    # Gabungan ApiService + StorageService
│   └── storage_service.dart    # Token, role, profil di flutter_secure_storage
├── widgets/
│   ├── animated_button.dart    # Tombol tactile + loading switcher
│   ├── fade_slide_entry.dart   # Animasi masuk elemen UI
│   ├── role_badge.dart         # Badge & warna identitas tiap role
│   ├── app_text_field.dart     # Input + validasi onUserInteraction
│   ├── animated_banner.dart    # Banner error/sukses beranimasi
│   ├── info_row.dart           # Baris label-nilai
│   └── tactile_press.dart      # Micro-interaction skala 0.97
├── screens/
│   ├── auth/
│   │   ├── splash_check_screen.dart
│   │   └── login_screen.dart
│   ├── customer/customer_home_screen.dart   # terisolasi untuk customer
│   ├── admin/admin_dashboard_screen.dart
│   ├── rental/rental_dashboard_screen.dart
│   ├── guide/guide_dashboard_screen.dart
│   └── shared/
│       ├── dashboard_scaffold.dart          # Kerangka dashboard mobile
│       └── forbidden_screen.dart            # 403
└── main.dart
```

---

## Status Pengembangan

- [x] Struktur folder dasar, tema UI mobile modern (60-30-10, Plus Jakarta Sans)
- [x] Alur Login → Dashboard role → Logout dengan animasi halus
- [x] Arsitektur 4 role + `role_router.dart` + `forbidden_screen.dart`
- [x] `CustomerHomeScreen` terisolasi & 3 dashboard mandiri (admin, rental, guide)
- [x] Simulasi login 4 role pada mode demo
- [ ] Integrasi endpoint REST API Laravel Sanctum (menunggu kontrak API final)
- [ ] Modul bisnis per role (penyewaan, stok, jadwal trip) setelah endpoint tersedia
