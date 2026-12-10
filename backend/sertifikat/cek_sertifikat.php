<?php
require __DIR__ . '/../config/api.php';
require __DIR__ . '/kelayakan.php';

endpoint('GET', function (mysqli $koneksi) {
    $id_pengguna = wajibId($_GET, 'id_pengguna');
    $id_kursus = wajibId($_GET, 'id_kursus');

    sukses([
        "syarat" => cekKelayakan($koneksi, $id_pengguna, $id_kursus),
        "sertifikat" => cariSertifikat($koneksi, $id_pengguna, $id_kursus),
    ]);
});
