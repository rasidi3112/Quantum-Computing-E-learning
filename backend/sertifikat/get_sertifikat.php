<?php
require __DIR__ . '/../config/api.php';

endpoint('GET', function (mysqli $koneksi) {
    $id_pengguna = wajibId($_GET, 'id_pengguna');

    kirim(ambilSemua(
        $koneksi,
        "SELECT * FROM sertifikat WHERE id_pengguna = ? ORDER BY id DESC",
        "i",
        $id_pengguna
    ));
});
