<?php
require __DIR__ . '/../config/api.php';

endpoint('POST', function (mysqli $koneksi) {
    $id = wajibId($_POST, 'id');
    $id_pengguna = wajibId($_POST, 'id_pengguna');
    $isi = trim($_POST['isi'] ?? '');
    if ($isi === '') {
        throw new InputTidakValid("Isi catatan tidak boleh kosong");
    }

    if (!ambilSatu($koneksi, "SELECT id FROM catatan WHERE id = ? AND id_pengguna = ?", "ii", $id, $id_pengguna)) {
        throw new InputTidakValid("Catatan tidak ditemukan");
    }
    jalankan($koneksi, "UPDATE catatan SET isi = ? WHERE id = ?", "si", $isi, $id);
    sukses(null, "Catatan diperbarui");
});
