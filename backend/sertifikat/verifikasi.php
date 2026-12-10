<?php
require __DIR__ . '/../config/api.php';

// Periksa keaslian sertifikat berdasarkan kodenya. Tidak menampilkan data akun.
endpoint('GET', function (mysqli $koneksi) {
    $kode = strtoupper(trim($_GET['kode'] ?? ''));
    if ($kode === '') {
        throw new InputTidakValid("Kode sertifikat wajib diisi");
    }

    $sertifikat = ambilSatu(
        $koneksi,
        "SELECT kode, nama_penerima, judul_kursus, skor_quiz, diterbitkan_pada
         FROM sertifikat WHERE kode = ?",
        "s",
        $kode
    );
    if (!$sertifikat) {
        gagal("Sertifikat tidak ditemukan");
        return;
    }
    sukses($sertifikat, "Sertifikat valid");
});
