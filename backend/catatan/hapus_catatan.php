<?php
require __DIR__ . '/../config/api.php';

endpoint('POST', function (mysqli $koneksi) {
    $id = wajibId($_POST, 'id');
    $id_pengguna = wajibId($_POST, 'id_pengguna');

    $stmt = jalankan($koneksi, "DELETE FROM catatan WHERE id = ? AND id_pengguna = ?", "ii", $id, $id_pengguna);
    if ($stmt->affected_rows === 0) {
        throw new InputTidakValid("Catatan tidak ditemukan");
    }
    sukses(null, "Catatan dihapus");
});
