<?php
require __DIR__ . '/../config/api.php';
require __DIR__ . '/kelayakan.php';

// Terbitkan sertifikat. Klaim berulang mengembalikan sertifikat yang sama.
endpoint('POST', function (mysqli $koneksi) {
    $id_pengguna = wajibId($_POST, 'id_pengguna');
    $id_kursus = wajibId($_POST, 'id_kursus');

    $sertifikat = cariSertifikat($koneksi, $id_pengguna, $id_kursus);
    if ($sertifikat) {
        sukses($sertifikat, "Sertifikat sudah diterbitkan");
        return;
    }

    $syarat = cekKelayakan($koneksi, $id_pengguna, $id_kursus);
    if (!$syarat['layak']) {
        throw new InputTidakValid("Selesaikan semua pelajaran dan lulus quiz terlebih dahulu");
    }

    $pengguna = ambilSatu($koneksi, "SELECT nama FROM pengguna WHERE id = ?", "i", $id_pengguna);
    $kursus = ambilSatu($koneksi, "SELECT judul FROM kursus WHERE id = ?", "i", $id_kursus);
    $kode = "QC-" . date('Y') . "-" . strtoupper(bin2hex(random_bytes(5)));

    jalankan(
        $koneksi,
        "INSERT INTO sertifikat (kode, id_pengguna, id_kursus, nama_penerima, judul_kursus, skor_quiz)
         VALUES (?, ?, ?, ?, ?, ?)",
        "siissi",
        $kode,
        $id_pengguna,
        $id_kursus,
        $pengguna['nama'],
        $kursus['judul'],
        $syarat['skor_quiz']
    );

    sukses(cariSertifikat($koneksi, $id_pengguna, $id_kursus), "Sertifikat berhasil diterbitkan");
});
