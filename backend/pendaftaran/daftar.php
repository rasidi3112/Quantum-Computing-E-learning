<?php
require __DIR__ . '/../config/api.php';

endpoint('POST', function (mysqli $koneksi) {
    $id_pengguna = wajibId($_POST, 'id_pengguna');
    $id_kursus = wajibId($_POST, 'id_kursus');

    $pendaftaran = ambilSatu(
        $koneksi,
        "SELECT id FROM pendaftaran WHERE id_pengguna = ? AND id_kursus = ?",
        "ii",
        $id_pengguna,
        $id_kursus
    );

    if ($pendaftaran) {
        gagal("Anda sudah terdaftar di kursus ini");
        return;
    }

    jalankan(
        $koneksi,
        "INSERT INTO pendaftaran (id_pengguna, id_kursus, tanggal_daftar) VALUES (?, ?, NOW())",
        "ii",
        $id_pengguna,
        $id_kursus
    );
    sukses(null, "Berhasil mendaftar kursus");
});
