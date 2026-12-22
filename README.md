# Quantum Computing E-Learning

A full-stack mobile e-learning application focused on Quantum Computing education. Built as a final project for Programming III course, Semester 3, Faculty of Engineering Computer Science University Of Bumigora

## Technology Stack

| Layer | Technology |
|-------|------------|
| Mobile Frontend | Flutter (Dart) |
| Backend API | PHP (REST API) |
| Database | MySQL |
| Local Server | XAMPP |

## Database Schema

| Table | Description |
|-------|-------------|
| `pengguna` | User accounts |
| `kursus`, `kategori`, `kursus_kategori` | Courses and their categories |
| `pelajaran` | Lessons within each course |
| `pendaftaran`, `progres` | Enrollments and lesson completion |
| `ulasan` | Course ratings and reviews |
| `quiz`, `soal_quiz`, `hasil_quiz` | Quizzes, questions and attempts |
| `sertifikat` | Issued certificates |
| `bookmark`, `catatan` | Saved items and lesson notes |

## Features

| Feature | Description |
|---------|-------------|
| Courses and lessons | Browse by category, enroll, read Markdown and LaTeX lessons, track progress, write reviews |
| Quiz and evaluation | Graded on the server, with answer review and attempt history |
| Quantum simulator | Build circuits of up to 4 qubits and see probabilities, measurements, Bloch spheres and amplitudes |
| Certificate of completion | Issued after all lessons are done and the quiz is passed, with PDF export and a verification code |
| Bookmarks and notes | Save courses and lessons, and write private notes per lesson |
| Offline learning | Download enrolled courses; progress made offline is sent once the connection returns |
| Study reminder | Daily local notification at a chosen time |
| Accounts | Registration, login, profile photo, account deletion, and an admin panel for course content |

## Project Structure

```
elearning_qc_api/
├── backend/
│   ├── auth/ kategori/ kursus/ pelajaran/ pendaftaran/
│   ├── pengguna/ progres/ ulasan/
│   ├── quiz/ sertifikat/ bookmark/ catatan/
│   ├── config/         # Database connection and shared request handling
│   └── sql/            # Database setup scripts
└── frontend/
    ├── lib/
    │   ├── screens/    # UI screens
    │   ├── services/   # API, offline storage, reminders, PDF
    │   ├── simulator/  # Quantum circuit engine
    │   └── widgets/    # Reusable components
    └── test/
```

## API Endpoints

Requests that change data use POST; the rest use GET.

| Folder | Endpoints |
|--------|-----------|
| `/auth` | `login.php`, `register.php` |
| `/kategori` | `get_kategori.php`, `tambah_kategori.php`, `update_kategori.php`, `hapus_kategori.php` |
| `/kursus` | `get_kursus.php`, `get_detail_kursus.php`, `get_kursus_by_kategori.php`, `tambah_kursus.php`, `update_kursus.php`, `hapus_kursus.php` |
| `/pelajaran` | `get_pelajaran.php`, `get_detail_pelajaran.php`, `tambah_pelajaran.php`, `update_pelajaran.php`, `hapus_pelajaran.php` |
| `/pendaftaran` | `daftar.php`, `batal_daftar.php`, `cek_status.php`, `get_pendaftaran.php` |
| `/progres` | `get_progres.php`, `update_progres.php`, `reset_progres.php`, `hapus_progres.php` |
| `/ulasan` | `get_ulasan.php`, `tambah_ulasan.php`, `update_ulasan.php`, `hapus_ulasan.php` |
| `/pengguna` | `get_statistik.php`, `update_profil.php`, `upload_foto.php`, `hapus_akun.php` |
| `/quiz` | `get_quiz.php`, `submit_quiz.php`, `get_riwayat.php` |
| `/sertifikat` | `cek_sertifikat.php`, `klaim_sertifikat.php`, `get_sertifikat.php`, `verifikasi.php` |
| `/bookmark` | `get_bookmark.php`, `toggle_bookmark.php` |
| `/catatan` | `get_catatan.php`, `tambah_catatan.php`, `update_catatan.php`, `hapus_catatan.php` |

## Installation

Requires XAMPP (PHP 7.4+, MySQL 5.7+ or MariaDB) and Flutter 3.32 or newer.

### Backend Setup

1. Clone this repository to your XAMPP htdocs directory, then start Apache and MySQL:
   ```bash
   git clone https://github.com/rasidi3112/Quantum-Computing-E-learning.git elearning_qc_api
   ```

2. From the `elearning_qc_api` folder, run the SQL scripts in order in the MySQL CLI or phpMyAdmin:
   ```sql
   source backend/sql/database_setup.sql
   source backend/sql/001_insert_kategori.sql
   source backend/sql/002_sync_kursus_kategori.sql
   source backend/sql/003_insert_kursus_quantum.sql
   source backend/sql/004_fitur_pembelajaran.sql
   source backend/sql/005_soal_quiz.sql
   ```
   Already have the database? Run only `004` and `005`.

3. Adjust the connection in `backend/config/database.php` if your MySQL user is not `root` without a password.

### Frontend Setup

```bash
cd elearning_qc_api/frontend
flutter pub get
flutter run
```

On a physical device, point the app to your computer's IP address:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.5/elearning_qc_api/backend
```

Run the tests with `flutter test`.

## Screenshots

### Application Overview

![Application Overview](screenshots/app_overview.png)

### Individual Screens

| Splash Screen | Welcome Screen |
|---------------|----------------|
| ![Splash Screen](screenshots/splash_screen.png) | ![Welcome Screen](screenshots/welcome_screen.png) |

| My Courses | Profile |
|------------|---------|
| ![My Courses](screenshots/my_courses_screen.png) | ![Profile](screenshots/profile_screen.png) |

## Course Requirements Compliance

- 14 database tables (minimum 7)
- Complete CRUD operations and user authentication
- Flutter mobile app, PHP API and MySQL database

---

Developed for Programming III Final Project | Faculty of Engineering Computer Science | Semester 3
