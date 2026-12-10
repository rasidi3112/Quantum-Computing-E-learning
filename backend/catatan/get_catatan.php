<?php
require __DIR__ . '/../config/api.php';

// Semua catatan pengguna, atau hanya untuk satu pelajaran jika id_pelajaran diisi
endpoint('GET', function (mysqli $koneksi) {
    $id_pengguna = wajibId($_GET, 'id_pengguna');

    $sql = "SELECT c.id, c.id_pelajaran, c.isi, c.dibuat_pada, c.diperbarui_pada,
                   p.judul AS judul_pelajaran, p.id_kursus, k.judul AS judul_kursus
            FROM catatan c
            JOIN pelajaran p ON c.id_pelajaran = p.id
            JOIN kursus k ON p.id_kursus = k.id
            WHERE c.id_pengguna = ?";

    if (isset($_GET['id_pelajaran'])) {
        $id_pelajaran = wajibId($_GET, 'id_pelajaran');
        kirim(ambilSemua($koneksi, "$sql AND c.id_pelajaran = ? ORDER BY c.id DESC", "ii", $id_pengguna, $id_pelajaran));
        return;
    }
    kirim(ambilSemua($koneksi, "$sql ORDER BY c.id DESC", "i", $id_pengguna));
});
