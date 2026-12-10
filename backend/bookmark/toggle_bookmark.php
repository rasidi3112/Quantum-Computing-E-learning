<?php
require __DIR__ . '/../config/api.php';

// Tambah bookmark jika belum ada, hapus jika sudah ada.
// Tanpa id_pelajaran, yang ditandai adalah kursusnya.
endpoint('POST', function (mysqli $koneksi) {
    $id_pengguna = wajibId($_POST, 'id_pengguna');
    $id_kursus = wajibId($_POST, 'id_kursus');
    $id_pelajaran = isset($_POST['id_pelajaran']) ? wajibId($_POST, 'id_pelajaran') : null;

    if ($id_pelajaran === null) {
        $ada = ambilSatu(
            $koneksi,
            "SELECT id FROM bookmark WHERE id_pengguna = ? AND id_kursus = ? AND id_pelajaran IS NULL",
            "ii",
            $id_pengguna,
            $id_kursus
        );
    } else {
        $ada = ambilSatu(
            $koneksi,
            "SELECT id FROM bookmark WHERE id_pengguna = ? AND id_pelajaran = ?",
            "ii",
            $id_pengguna,
            $id_pelajaran
        );
    }

    if ($ada) {
        jalankan($koneksi, "DELETE FROM bookmark WHERE id = ?", "i", $ada['id']);
        sukses(["ditandai" => false], "Bookmark dihapus");
        return;
    }

    jalankan(
        $koneksi,
        "INSERT INTO bookmark (id_pengguna, id_kursus, id_pelajaran) VALUES (?, ?, ?)",
        "iii",
        $id_pengguna,
        $id_kursus,
        $id_pelajaran
    );
    sukses(["ditandai" => true], "Disimpan ke bookmark");
});
