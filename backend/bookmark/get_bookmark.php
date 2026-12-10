<?php
require __DIR__ . '/../config/api.php';

endpoint('GET', function (mysqli $koneksi) {
    $id_pengguna = wajibId($_GET, 'id_pengguna');

    kirim(ambilSemua(
        $koneksi,
        "SELECT b.id, b.id_kursus, b.id_pelajaran, b.dibuat_pada,
                k.judul AS judul_kursus, k.deskripsi, k.tingkat, k.warna_tema, k.gambar_thumbnail,
                p.judul AS judul_pelajaran
         FROM bookmark b
         JOIN kursus k ON b.id_kursus = k.id
         LEFT JOIN pelajaran p ON b.id_pelajaran = p.id
         WHERE b.id_pengguna = ?
         ORDER BY b.id DESC",
        "i",
        $id_pengguna
    ));
});
