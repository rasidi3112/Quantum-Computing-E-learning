<?php
require __DIR__ . '/../config/api.php';

// Nilai jawaban di server, simpan hasilnya, lalu kirim pembahasan.
endpoint('POST', function (mysqli $koneksi) {
    $id_quiz = wajibId($_POST, 'id_quiz');
    $id_pengguna = wajibId($_POST, 'id_pengguna');

    // Format: {"<id_soal>": "a", ...}
    $jawaban = json_decode($_POST['jawaban'] ?? '', true);
    if (!is_array($jawaban)) {
        throw new InputTidakValid("Format jawaban tidak valid");
    }

    $quiz = ambilSatu($koneksi, "SELECT id, id_kursus, nilai_lulus FROM quiz WHERE id = ?", "i", $id_quiz);
    if (!$quiz) {
        throw new InputTidakValid("Quiz tidak ditemukan");
    }

    $terdaftar = ambilSatu(
        $koneksi,
        "SELECT id FROM pendaftaran WHERE id_pengguna = ? AND id_kursus = ?",
        "ii",
        $id_pengguna,
        $quiz['id_kursus']
    );
    if (!$terdaftar) {
        throw new InputTidakValid("Daftar kursus terlebih dahulu untuk mengerjakan quiz");
    }

    $soal = ambilSemua(
        $koneksi,
        "SELECT id, jawaban_benar, pembahasan FROM soal_quiz WHERE id_quiz = ? ORDER BY urutan",
        "i",
        $id_quiz
    );
    if (!$soal) {
        throw new InputTidakValid("Quiz ini belum memiliki soal");
    }

    $jumlah_benar = 0;
    $pembahasan = [];
    foreach ($soal as $s) {
        $dipilih = $jawaban[$s['id']] ?? null;
        $benar = $dipilih === $s['jawaban_benar'];
        $jumlah_benar += $benar ? 1 : 0;
        $pembahasan[] = [
            "id_soal" => (int) $s['id'],
            "dipilih" => is_string($dipilih) ? $dipilih : null,
            "jawaban_benar" => $s['jawaban_benar'],
            "benar" => $benar,
            "pembahasan" => $s['pembahasan'],
        ];
    }

    $jumlah_soal = count($soal);
    $skor = (int) round($jumlah_benar / $jumlah_soal * 100);
    $lulus = $skor >= (int) $quiz['nilai_lulus'];

    jalankan(
        $koneksi,
        "INSERT INTO hasil_quiz (id_quiz, id_pengguna, skor, jumlah_benar, jumlah_soal, lulus)
         VALUES (?, ?, ?, ?, ?, ?)",
        "iiiiii",
        $id_quiz,
        $id_pengguna,
        $skor,
        $jumlah_benar,
        $jumlah_soal,
        (int) $lulus
    );

    sukses([
        "skor" => $skor,
        "jumlah_benar" => $jumlah_benar,
        "jumlah_soal" => $jumlah_soal,
        "nilai_lulus" => (int) $quiz['nilai_lulus'],
        "lulus" => $lulus,
        "pembahasan" => $pembahasan,
    ], $lulus ? "Selamat, Anda lulus" : "Belum lulus, silakan coba lagi");
});
