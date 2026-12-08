-- Tabel untuk quiz, sertifikat, bookmark, dan catatan.
-- Aman dijalankan ulang. Jalankan setelah database_setup.sql.

USE elearning_qc;
SET NAMES utf8mb4;

-- Satu kursus memiliki paling banyak satu quiz
CREATE TABLE IF NOT EXISTS quiz (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_kursus INT NOT NULL,
    judul VARCHAR(200) NOT NULL,
    deskripsi TEXT,
    nilai_lulus INT NOT NULL DEFAULT 70,
    dibuat_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_quiz_kursus (id_kursus),
    FOREIGN KEY (id_kursus) REFERENCES kursus(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS soal_quiz (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_quiz INT NOT NULL,
    urutan INT NOT NULL,
    pertanyaan TEXT NOT NULL,
    opsi_a VARCHAR(255) NOT NULL,
    opsi_b VARCHAR(255) NOT NULL,
    opsi_c VARCHAR(255) NOT NULL,
    opsi_d VARCHAR(255) NOT NULL,
    jawaban_benar CHAR(1) NOT NULL,
    pembahasan TEXT,
    UNIQUE KEY uk_soal_urutan (id_quiz, urutan),
    FOREIGN KEY (id_quiz) REFERENCES quiz(id) ON DELETE CASCADE
);

-- Setiap percobaan disimpan sebagai riwayat evaluasi
CREATE TABLE IF NOT EXISTS hasil_quiz (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_quiz INT NOT NULL,
    id_pengguna INT NOT NULL,
    skor INT NOT NULL,
    jumlah_benar INT NOT NULL,
    jumlah_soal INT NOT NULL,
    lulus TINYINT NOT NULL DEFAULT 0,
    dikerjakan_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_quiz) REFERENCES quiz(id) ON DELETE CASCADE,
    FOREIGN KEY (id_pengguna) REFERENCES pengguna(id) ON DELETE CASCADE
);

-- Nama dan judul disalin saat terbit agar isi sertifikat tidak berubah
-- ketika profil diperbarui atau kursusnya dihapus
CREATE TABLE IF NOT EXISTS sertifikat (
    id INT AUTO_INCREMENT PRIMARY KEY,
    kode VARCHAR(32) NOT NULL,
    id_pengguna INT NOT NULL,
    id_kursus INT DEFAULT NULL,
    nama_penerima VARCHAR(100) NOT NULL,
    judul_kursus VARCHAR(200) NOT NULL,
    skor_quiz INT DEFAULT NULL,
    diterbitkan_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_sertifikat_kode (kode),
    UNIQUE KEY uk_sertifikat_pengguna_kursus (id_pengguna, id_kursus),
    FOREIGN KEY (id_pengguna) REFERENCES pengguna(id) ON DELETE CASCADE,
    FOREIGN KEY (id_kursus) REFERENCES kursus(id) ON DELETE SET NULL
);

-- id_pelajaran NULL berarti yang ditandai adalah kursusnya
CREATE TABLE IF NOT EXISTS bookmark (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_pengguna INT NOT NULL,
    id_kursus INT NOT NULL,
    id_pelajaran INT DEFAULT NULL,
    dibuat_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_pengguna) REFERENCES pengguna(id) ON DELETE CASCADE,
    FOREIGN KEY (id_kursus) REFERENCES kursus(id) ON DELETE CASCADE,
    FOREIGN KEY (id_pelajaran) REFERENCES pelajaran(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS catatan (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_pengguna INT NOT NULL,
    id_pelajaran INT NOT NULL,
    isi TEXT NOT NULL,
    dibuat_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    diperbarui_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (id_pengguna) REFERENCES pengguna(id) ON DELETE CASCADE,
    FOREIGN KEY (id_pelajaran) REFERENCES pelajaran(id) ON DELETE CASCADE
);
