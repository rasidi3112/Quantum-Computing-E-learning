<?php
require __DIR__ . '/../config/api.php';

endpoint('GET', function (mysqli $koneksi) {
    $id_pengguna = wajibId($_GET, 'id_pengguna');

    kirim(ambilSemua(
        $koneksi,
        "SELECT h.id, h.skor, h.jumlah_benar, h.jumlah_soal, h.lulus, h.dikerjakan_pada,
                q.judul AS judul_quiz, k.judul AS judul_kursus
         FROM hasil_quiz h
         JOIN quiz q ON h.id_quiz = q.id
         JOIN kursus k ON q.id_kursus = k.id
         WHERE h.id_pengguna = ?
         ORDER BY h.id DESC",
        "i",
        $id_pengguna
    ));
});
