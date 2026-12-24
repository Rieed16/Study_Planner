# StudyPlanner

Aplikasi mobile berbasis Flutter untuk membantu mahasiswa menyatukan catatan kuliah, jadwal kuliah, daftar tugas dengan kalender tenggat, serta fitur belajar Flashcard dalam satu tempat dengan pendekatan **offline-first**.

## Fitur Utama
- **Autentikasi & Akun (Firebase Auth)**
  - Masuk, daftar akun baru, dan lupa kata sandi (reset password via email).
  - Sesi pengguna tetap aktif melalui `AuthGate` (`StreamBuilder<User?>`).
  - Mengingat email login terakhir, peringatan error inline, penghitung percobaan gagal, dan tombol reset form.
- **Dashboard**
  - Ringkasan tanggal hari ini, jumlah catatan, jadwal kuliah hari ini, dan daftar tugas yang mendekati tenggat.
- **Catatan Kuliah**
  - Daftar catatan dengan filter per mata kuliah (`ChoiceChip`), penanda catatan penting, tambah/ubah/hapus catatan, dan halaman detail catatan.
  - Sinkronisasi cloud per pengguna melalui Cloud Firestore (`users/{uid}/notes`) dengan Security Rules.
- **Jadwal Kuliah**
  - Pengelompokan jadwal per hari (diurutkan dari jam paling pagi), penanda hari ini, serta tambah dan hapus jadwal.
- **Daftar Tugas & Kalender Tenggat**
  - Kalender bulanan dengan penanda warna status tugas (mendesak, aktif, selesai).
  - Filter tugas **Aktif / Selesai** dan countdown tenggat waktu.
  - Mengambil tugas dari REST API (`GET /todos`) dan menyimpan ke penyimpanan lokal (offline-first).
  - Menambah tugas baru (`POST /todos` + simpan lokal), menandai selesai/urungkan via `SnackBar`, serta menampilkan banner **Mode Offline** saat tidak terhubung ke server.
- **Belajar (Flashcard)**
  - Progres hafalan keseluruhan dan daftar koleksi yang perlu dilanjutkan.
  - Kelola koleksi dan kartu flashcard (tambah, ubah, hapus, pilihan warna).
  - Sesi belajar interaktif dengan kartu bolak-balik (`FlipCard`), navigasi geser (`SwipeDeck`), acak kartu, dan ringkasan hasil sesi.
- **Drawer & Pengaturan**
  - `AppDrawer` menampilkan profil pengguna, navigasi cepat, pemilih tema instan, toggle **Mode Gelap**, tautan ke halaman **Pengaturan**, dan tombol **Keluar** dengan dialog konfirmasi.
  - **4 Preset Tema Visual** (masing-masing mendukung Light Mode & Dark Mode):
    - **Cozy Study** *(default)* — hangat & tenang.
    - **Forest Calm** — sejuk hijau daun.
    - **Ocean Mist** — fokus & jernih.
    - **Pastel Soft** — ceria & lembut.
  - Penyimpanan preferensi tema, mode gelap, mata kuliah terakhir, dan email terakhir menggunakan `SharedPreferencesAsync`.
  - Opsi **Reset Cache Lokal** untuk menghapus cache dan mengembalikan data serta preferensi awal.
- **Notifikasi (Firebase Cloud Messaging)**
  - Permintaan izin notifikasi, penyimpanan FCM device token ke profil pengguna (`users/{uid}`), dan penampilan pesan *foreground* melalui `SnackBar`.

## Endpoint REST API
Base URL: `https://jsonplaceholder.typicode.com`
- `GET /todos?_limit=12` — Mengambil daftar tugas.
- `POST /todos` — Mengirim tugas baru.

## Struktur Data

### SQLite (`study_planner.db` — Android/iOS, fallback in-memory di Web)
- **`notes`**: `id`, `title`, `content`, `course`, `isImportant`
- **`schedules`**: `id`, `course`, `day`, `time`, `room`
- **`tasks`**: `id`, `title`, `dueDate` (ISO-8601), `isDone`
- **`flashcard_collections`**: `id`, `name`, `description`, `colorIndex`
- **`flashcards`**: `id`, `collectionId`, `question`, `answer`, `isMastered`

### Cloud Firestore
- **`users/{uid}`**: `uid`, `email`, `displayName` *(opsional)*, `fcmToken` *(opsional)*, `updatedAt`
- **`users/{uid}/notes/{noteId}`**: `title`, `content`, `course`, `isImportant`, `updatedAt`

## Struktur Folder
```text
lib/
  main.dart
  auth_gate.dart
  firebase_options.dart
  theme/          # AppColors, StudyPalette (ThemeExtension), AppTheme
  models/         # NoteModel, ScheduleModel, TaskModel, Flashcard
  state/          # AccountState, ThemeState, StudyState, FlashcardState
  services/       # AuthService, ProfileService, NoteService, ApiService, StudyRepository
  messaging/      # MessagingService (FCM)
  storage/        # SettingsStorage (SharedPreferencesAsync), DatabaseHelper (SQLite)
  utils/          # Validator form bersama
  widgets/        # AppDrawer, TaskCalendar, FlipCard, SwipeDeck, komponen Flashcard
  pages/          # Login, Register, Dashboard, Catatan, Jadwal, Tugas, Belajar, Pengaturan
test/
  helpers/        # Fake services & repository
  unit/           # Unit test model, state, dan service
  widget/         # Widget test halaman
integration_test/ # Integration test alur utama aplikasi
firestore.rules   # Firestore Security Rules
```

## Cara Menjalankan Aplikasi
1. Pastikan Flutter SDK sudah terpasang (`flutter --version`).
2. Unduh dependencies:
   ```bash
   flutter pub get
   ```
3. Jalankan analisis statis:
   ```bash
   flutter analyze
   ```
4. Jalankan aplikasi:
   ```bash
   flutter run
   ```
   Untuk menjalankan di browser Web (misalnya Edge):
   ```bash
   flutter run -d edge
   ```

## Cara Menjalankan Test
- Unit & Widget test:
  ```bash
  flutter test
  ```
- Integration test (membutuhkan emulator atau perangkat terhubung):
  ```bash
  flutter test integration_test/app_test.dart
  ```
