# Lokara

**Lokara** adalah aplikasi marketplace berbasis Flutter yang dikembangkan sebagai proyek akademik. Aplikasi ini dirancang untuk mempertemukan pembeli dan penjual dalam satu platform digital, dengan fokus awal pada Balikpapan, Kalimantan Timur, dan potensi pengembangan ke wilayah Indonesia.

## Teknologi

- **Frontend:** Flutter & Dart
- **Backend:** Supabase
- **Database:** PostgreSQL
- **Authentication:** Supabase Auth (Google OAuth & Email/Password)
- **State Management:** Riverpod
- **Navigation:** GoRouter

## Fitur Utama

- Autentikasi pengguna.
- Mode Buyer dan Seller dalam satu akun.
- Onboarding dan verifikasi Seller.
- Pengelolaan profil pengguna.
- Fitur marketplace untuk pembeli dan penjual.

*Fitur akan dikembangkan secara bertahap mengikuti spesifikasi dan hasil analisis proyek.*

## Struktur Repository

```text
lokara/
├── android/                  # Konfigurasi platform Android
├── context/                  # Spesifikasi dan dokumentasi proyek
├── lib/                      # Source code Flutter
├── rea-research-references/  # Referensi dan hasil riset
├── test/                     # Automated tests
├── web/                      # Konfigurasi platform Web
├── .gitignore
├── README.md
├── pubspec.yaml
└── pubspec.lock
```

## Persyaratan

- Flutter SDK
- Dart SDK
- Android Studio / Android SDK
- Akun dan project Supabase

## Instalasi

Clone repository:

```bash
git clone <repository-url>
cd lokara
```

Instal dependencies:

```bash
flutter pub get
```

Buat file `.env` pada root proyek:

```env
SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

Jalankan aplikasi:

```bash
flutter run
```

Untuk menjalankan melalui Chrome:

```bash
flutter run -d chrome --web-port=8080
```

## Dokumentasi

Dokumentasi pengembangan, spesifikasi fitur, arsitektur, dan aturan kerja AI coding agent tersedia di folder `context/`.

Hasil penelitian, analisis kompetitor, referensi UI/UX, reverse engineering, dan keputusan produk tersedia di folder `rea-research-references/`.

## Status Pengembangan

Lokara masih dalam tahap analisis dan pengembangan bertahap. Implementasi fitur mengikuti spesifikasi, hasil penelitian, dan keputusan arsitektur yang telah ditetapkan.

## Catatan Keamanan

- Jangan commit file `.env`.
- Gunakan Supabase Publishable Key pada aplikasi Flutter.
- Jangan pernah menyimpan Supabase Secret Key atau `service_role` key di sisi client.
- Terapkan Row Level Security (RLS) untuk melindungi data pengguna.