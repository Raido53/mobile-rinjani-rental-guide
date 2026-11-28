# Rinjani Rental — Aplikasi Mobile (Kerangka Awal)

Kerangka awal **aplikasi mobile Flutter** untuk proyek integrasi sistem **Rinjani Rental**, dikerjakan oleh **Anggota B**.

Saat ini aplikasi baru mencakup fondasi: tema UI, alur **Login → Home → Logout**, penyimpanan token, dan lapisan layanan HTTP. Semua data masih **simulasi/dummy** — belum terhubung ke REST API Laravel Sanctum milik **Anggota A**. Integrasi nyata dikerjakan pada tahap berikutnya setelah kontrak JSON final disepakati.

**Alur yang sudah bisa dicoba (mode dummy):**
- Splash → cek token tersimpan → Login atau langsung ke Home
- Login: email apa pun yang valid + kata sandi `rinjani123`
- Home: identitas sesi, token ter-mask, tombol **Uji koneksi API**, tombol **Keluar**

---

## Prasyarat

| Kebutuhan | Keterangan |
| --- | --- |
| **Flutter SDK** | Stable, sudah tercatat jalan di Flutter 3.47.7 / Dart 3.13.5 |
| **Dart** | Ikut terpasang bersama Flutter SDK |
| **Android Emulator / HP fisik** | Emulator Android Studio (disarankan) atau perangkat Android dengan USB debugging aktif |
| **Koneksi internet** | Diperlukan sekali saat `flutter pub get` (mengunduh package) |

Cek instalasi:

```bash
flutter --version
flutter doctor
```

---

## Cara Menjalankan

### 1. Clone & masuk ke direktori proyek

```bash
git clone https://github.com/Raido53/mobile-rinjani-rental-guide.git
cd mobile-rinjani-rental-guide
```

### 2. Unduh package

```bash
flutter pub get
```

Package utama yang dipakai kerangka ini: `http` (panggilan REST), `flutter_secure_storage` (penyimpanan token Sanctum), `google_fonts` (tipografi Plus Jakarta Sans).

### 3. Cek perangkat yang tersedia

```bash
flutter devices
```

Jika emulator belum muncul, jalankan dulu emulator dari Android Studio (Device Manager), lalu ulangi perintah di atas.

### 4. Jalankan aplikasi

```bash
flutter run
```

Jika lebih dari satu perangkat terdeteksi, pilih dengan `flutter run -d <device-id>`.

---

## Catatan Konfigurasi Awal

Pengaturan alamat API **belum dipisah ke file tersendiri**. Untuk sementara letaknya di bagian atas kelas `ApiService`:

**`lib/data/api_service.dart`**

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

- `10.0.2.2:8000` adalah alamat `localhost` komputer dari dalam **emulator Android**. Untuk HP fisik, ganti dengan IP LAN komputer (mis. `http://192.168.1.10:8000/api`).
- Nilai bisa ditimpa tanpa mengubah kode:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api
```

- Saat endpoint Laravel Sanctum Anggota A siap, matikan mode dummy:

```bash
flutter run --dart-define=USE_DUMMY_API=false
```

Tiga titik `// TODO: Sambungkan ke endpoint Anggota A` di file yang sama menandai bagian yang perlu disesuaikan dengan kontrak JSON final: `POST /login`, `GET /me`, dan `POST /logout`.

---

## Status Pengembangan

- [x] Struktur folder dasar & tema UI modern
- [x] Simulasi alur Login & Home
- [ ] Integrasi endpoint REST API Laravel Sanctum (menunggu kontrak API final)

---

## Struktur Singkat

```
lib/
├── app.dart                  # MaterialApp & tema
├── main.dart                 # Entry point
├── core/                     # Durasi animasi & transisi halaman
├── data/                     # ApiService + AuthRepository (secure storage)
├── models/                   # AppUser, AuthSession
├── screens/                  # Splash, Login, Home
├── theme/                    # Palet warna & ThemeData
└── widgets/                  # Tombol, input, banner, animasi bersama
```
