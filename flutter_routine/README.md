# ROUTINE

> Habit tracker dengan mekanisme presensi unik berbasis sidik jari — cepat, fokus, dan menyenangkan.

**Versi:** 1.0.0
**Platform:** Android & iOS (Flutter)
**Bahasa default:** Indonesia

---

## ✨ Fitur Utama

- 🎯 **Presensi Sidik Jari** — Setiap habit di-tap satu kali pakai tombol fingerprint besar, lalu card meluncur ke kanan.
- 🎉 **Animasi & Confetti** — Tiap presensi selesai disambut confetti + haptic feedback.
- 🗓️ **Rekap Bulanan** — Kalender interaktif + pie chart kontribusi per habit + completion rate.
- 📊 **Statistik & Streak** — Current streak, longest streak, heatmap 14 minggu ala GitHub.
- 💬 **Quote Harian Motivasi** (konsisten per tanggal).
- 🏷️ **Kategori Habit** — Kesehatan, Produktivitas, Mindfulness, Sosial, Keuangan, Lainnya.
- ↩️ **Undo Presensi 5 detik** — Jaga-jaga salah tekan.
- 🔔 **Pengingat Harian** — Notifikasi lokal jam yang bisa diatur.
- 🌓 **Dark mode** + mengikuti sistem.
- 📴 **100% Offline** — Semua data di-local dengan Hive.

---

## 📁 Struktur Project

```
flutter_routine/
├── pubspec.yaml
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── theme/             # AppTheme, AppColors
│   │   ├── constants/         # Icons, Suggestions, Quotes, Categories
│   │   └── utils/             # Date & Haptic helpers
│   ├── data/
│   │   ├── models/            # Habit, DailyCompletion, UserProfile, UserStreak
│   │   ├── repositories/      # Habit, Completion, User repositories
│   │   └── services/          # Hive, Notifications
│   └── presentation/
│       ├── providers/         # Riverpod (habit, completion, user, settings, theme)
│       ├── screens/
│       │   ├── splash_screen.dart
│       │   ├── onboarding/    # Onboarding + Add Initial Habits
│       │   ├── home/          # Home + All Completed
│       │   ├── rekap/         # Rekap + Daily Detail
│       │   ├── statistik/     # Statistik & Heatmap
│       │   ├── profil/        # Profil & Pengaturan
│       │   ├── habit/         # Add/Edit Habit + Habit List
│       │   └── main_navigation.dart
│       └── widgets/           # HabitCard, FingerprintButton, ProgressRing, Heatmap, QuoteCard, Pickers
└── README.md
```

---

## 🚀 Cara Menjalankan

### Prasyarat
- **Flutter 3.27+** (stable channel)
- Android Studio / VS Code + Flutter plugin
- Perangkat Android 8.0+ atau iOS 12+ (atau emulator)

### Langkah
```bash
# 1. Masuk ke folder project
cd flutter_routine

# 2. Install dependencies
flutter pub get

# 3. Jalankan aplikasi
flutter run
```

> **Catatan:** Project ini **belum di-scaffold** dengan folder Android/iOS native lengkap. Jika folder `android/` dan `ios/` belum ada atau belum lengkap, jalankan dulu:
>
> ```bash
> flutter create . --project-name routine --org com.routine
> ```
>
> Perintah di atas akan menambahkan folder `android/` dan `ios/` bawaan tanpa menimpa `lib/` dan `pubspec.yaml`.

---

## 🔧 Konfigurasi Notifikasi

### Android (`android/app/src/main/AndroidManifest.xml`)
Tambahkan di dalam `<manifest>`:
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

### iOS (`ios/Runner/Info.plist`)
Sudah di-handle oleh package `flutter_local_notifications`. Saat pertama kali dipicu, iOS akan meminta izin notifikasi ke pengguna.

---

## 📐 Arsitektur Singkat

- **State Management:** Riverpod 2.x (`StateNotifier` + `Provider`).
- **Storage:** Hive (offline-first). TypeAdapter **manual** (tanpa `build_runner`) untuk semua model.
- **Model utama:**
  - `Habit` (id, name, iconKey, colorIndex, category, description, isActive, timestamps)
  - `DailyCompletion` (id, habitId, dateKey, completionDate, completedAt)
  - `UserProfile` (name, createdAt, lastActive, onboardingDone)
  - `UserStreak` (computed at runtime dari DailyCompletion)
- **Boxes:** `habits`, `completions`, `profile`, `settings`.
- **Key presensi:** `<habitId>_<yyyy-MM-dd>` — memastikan 1 habit hanya bisa di-presensi sekali per hari.

---

## 🎨 Design System

- **Font:** Plus Jakarta Sans (Google Fonts).
- **Palet:** Hijau (`#22C55E` primary), Biru (`#3B82F6`), Oranye (`#F97316`).
- **Material 3** + dark mode.
- 12 warna habit card, 30+ ikon builtin.

---

## 🗂️ Roadmap (Out of MVP v1.0)

- Frekuensi habit non-harian (mingguan, custom).
- Cloud sync + multi-device (Firebase Auth + Firestore).
- Gamification (poin, level, badge).
- Social sharing streak.
- Reminder per habit individual.
- Export data CSV.
- i18n (Bahasa Inggris).

---

## 📜 Lisensi

Aplikasi ini dibuat dari PRD kustom. Bebas digunakan untuk keperluan pribadi & pembelajaran.
