<?php
require __DIR__ . '/../config/api.php';

endpoint('POST', function (mysqli $koneksi) {
    $id_pengguna = wajibId($_POST, 'id_pengguna');
    $id_pelajaran = wajibId($_POST, 'id_pelajaran');
    $isi = trim($_POST['isi'] ?? '');
    if ($isi === '') {
        throw new InputTidakValid("Isi catatan tidak boleh kosong");
    }

    jalankan(
        $koneksi,
        "INSERT INTO catatan (id_pengguna, id_pelajaran, isi) VALUES (?, ?, ?)",
        "iis",
        $id_pengguna,
        $id_pelajaran,
        $isi
    );
    sukses(["id" => $koneksi->insert_id], "Catatan disimpan");
});
