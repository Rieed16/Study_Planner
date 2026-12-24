# StudyPlanner (Catatan dan Jadwal Kuliah)

Aplikasi Flutter untuk menyatukan catatan kuliah, jadwal kuliah, dan daftar tugas mahasiswa dalam satu tempat dengan pendekatan **offline-first** dan palet warna pastel modern.

## Fitur Utama (Minggu 1)
- **Dashboard**: Ringkasan jadwal kuliah hari ini, jumlah catatan, tugas aktif, dan daftar tugas yang mendekati tenggat.
- **Catatan Kuliah**: Daftar catatan dengan filter per mata kuliah (`ChoiceChip`), penanda catatan penting, tambah/hapus catatan, dan navigasi ke halaman detail dengan passing object `NoteModel`.
- **Jadwal Kuliah**: Daftar jadwal kuliah tersimpan di SQLite (dengan seed data awal) beserta fitur tambah dan hapus jadwal.
- **Daftar Tugas (Offline-First)**:
  - Mengambil tugas dari REST API (`GET /todos`) dan menyimpannya ke SQLite.
  - Menampilkan banner **Mode Offline** dan data cache SQLite ketika koneksi gagal atau timeout (10 detik).
  - Menandai tugas selesai/belum selesai, menyoroti tugas mendekati tenggat, dan membuat tugas baru (`POST /todos` + simpan lokal).
- **Belajar (Flashcard)**: Koleksi flashcard berwarna, tambah/ubah/hapus koleksi dan kartu, animasi flip jawaban, geser antar kartu, penanda hafal, dan ringkasan sesi.
- **Pengaturan**: Toggle Dark Mode (`SharedPreferencesAsync`), informasi mata kuliah terakhir yang dibuka, dan reset cache lokal.

## Endpoint REST API
Base URL: `https://jsonplaceholder.typicode.com`
- `GET /todos?_limit=12` — Mengambil daftar tugas simulasi dari dosen.
- `POST /todos` — Mengirim tugas baru ke server.

## Struktur Tabel SQLite (`study_planner.db`)
1. **`notes`**
   - `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
   - `title` (`TEXT NOT NULL`)
   - `content` (`TEXT NOT NULL`)
   - `course` (`TEXT NOT NULL`)
   - `isImportant` (`INTEGER NOT NULL DEFAULT 0`)
2. **`schedules`**
   - `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
   - `course` (`TEXT NOT NULL`)
   - `day` (`TEXT NOT NULL`)
   - `time` (`TEXT NOT NULL`)
   - `room` (`TEXT NOT NULL`)
3. **`tasks`**
   - `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
   - `title` (`TEXT NOT NULL`)
   - `dueDate` (`TEXT NOT NULL` — format ISO-8601)
   - `isDone` (`INTEGER NOT NULL DEFAULT 0`)

4. **`flashcard_collections`** (skema versi 2)
   - `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
   - `name` (`TEXT NOT NULL`)
   - `description` (`TEXT NOT NULL`)
   - `colorIndex` (`INTEGER NOT NULL DEFAULT 0`)
5. **`flashcards`**
   - `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
   - `collectionId` (`INTEGER NOT NULL`)
   - `question` (`TEXT NOT NULL`)
   - `answer` (`TEXT NOT NULL`)
   - `isMastered` (`INTEGER NOT NULL DEFAULT 0`)

## Cara Menjalankan Project
1. Pastikan Flutter SDK sudah terpasang (`flutter --version`).
2. Unduh seluruh dependency:
   ```bash
   flutter pub get
   ```
3. Periksa analisis statis:
   ```bash
   flutter analyze
   ```
4. Jalankan aplikasi di emulator atau perangkat Android/iOS:
   ```bash
   flutter run
   ```

## Kesiapan Integrasi Firebase (Minggu 2)
- `lib/firebase_options.dart` sudah tersedia.
- Model (`NoteModel`, `ScheduleModel`, `TaskModel`) sudah memiliki serialisasi `toJson` dan `fromJson`.
- `StudyRepository` memisahkan sumber data dari UI sehingga siap dihubungkan dengan Firebase Auth, Cloud Firestore, dan Firebase Cloud Messaging (FCM) pada Minggu 2.
