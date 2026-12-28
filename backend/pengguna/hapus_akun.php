<?php
require __DIR__ . '/../config/api.php';

endpoint('POST', function (mysqli $koneksi) {
    $id = wajibId($_POST, 'id');
    $stmt = jalankan($koneksi, "DELETE FROM pengguna WHERE id = ?", "i", $id);

    if ($stmt->affected_rows === 0) {
        throw new InputTidakValid("Pengguna tidak ditemukan");
    }

    sukses(null, "Akun dan semua data terkait berhasil dihapus");
});
