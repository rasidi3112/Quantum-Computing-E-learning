<?php
require __DIR__ . '/../config/api.php';

// Ambil quiz sebuah kursus. Kunci jawaban sengaja tidak dikirim ke aplikasi.
endpoint('GET', function (mysqli $koneksi) {
    $id_kursus = wajibId($_GET, 'id_kursus');
    $id_pengguna = wajibId($_GET, 'id_pengguna');

    $quiz = ambilSatu(
        $koneksi,
        "SELECT id, id_kursus, judul, deskripsi, nilai_lulus FROM quiz WHERE id_kursus = ?",
        "i",
        $id_kursus
    );
    $soal = $quiz ? ambilSemua(
        $koneksi,
        "SELECT id, urutan, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d
         FROM soal_quiz WHERE id_quiz = ? ORDER BY urutan",
        "i",
        $quiz['id']
    ) : [];

    if (!$soal) {
        sukses(null, "Kursus ini belum memiliki quiz");
        return;
    }

    $riwayat = ambilSatu(
        $koneksi,
        "SELECT COUNT(*) AS percobaan, MAX(skor) AS skor_terbaik, MAX(lulus) AS lulus
         FROM hasil_quiz WHERE id_quiz = ? AND id_pengguna = ?",
        "ii",
        $quiz['id'],
        $id_pengguna
    );

    $quiz['soal'] = $soal;
    $quiz['percobaan'] = (int) $riwayat['percobaan'];
    $quiz['skor_terbaik'] = $riwayat['skor_terbaik'] === null ? null : (int) $riwayat['skor_terbaik'];
    $quiz['lulus'] = (bool) $riwayat['lulus'];
    sukses($quiz);
});
