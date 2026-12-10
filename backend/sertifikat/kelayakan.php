<?php
// Syarat sertifikat: semua pelajaran selesai, dan quiz lulus jika kursus memilikinya.
function cekKelayakan(mysqli $koneksi, $id_pengguna, $id_kursus)
{
    $pelajaran = ambilSatu(
        $koneksi,
        "SELECT COUNT(*) AS total FROM pelajaran WHERE id_kursus = ?",
        "i",
        $id_kursus
    );
    $selesai = ambilSatu(
        $koneksi,
        "SELECT COUNT(DISTINCT pr.id_pelajaran) AS total
         FROM progres pr
         JOIN pendaftaran pd ON pr.id_pendaftaran = pd.id
         JOIN pelajaran pl ON pr.id_pelajaran = pl.id
         WHERE pd.id_pengguna = ? AND pd.id_kursus = ? AND pl.id_kursus = ? AND pr.status = 'selesai'",
        "iii",
        $id_pengguna,
        $id_kursus,
        $id_kursus
    );
    $quiz = ambilSatu(
        $koneksi,
        "SELECT q.nilai_lulus, MAX(h.skor) AS skor_terbaik, MAX(h.lulus) AS lulus
         FROM quiz q
         LEFT JOIN hasil_quiz h ON h.id_quiz = q.id AND h.id_pengguna = ?
         WHERE q.id_kursus = ? AND EXISTS (SELECT 1 FROM soal_quiz s WHERE s.id_quiz = q.id)
         GROUP BY q.id, q.nilai_lulus",
        "ii",
        $id_pengguna,
        $id_kursus
    );

    $total = (int) $pelajaran['total'];
    $jumlah_selesai = (int) $selesai['total'];
    $quiz_lulus = $quiz ? (bool) $quiz['lulus'] : true;

    return [
        "total_pelajaran" => $total,
        "pelajaran_selesai" => $jumlah_selesai,
        "ada_quiz" => (bool) $quiz,
        "nilai_lulus" => $quiz ? (int) $quiz['nilai_lulus'] : null,
        "skor_quiz" => $quiz && $quiz['skor_terbaik'] !== null ? (int) $quiz['skor_terbaik'] : null,
        "quiz_lulus" => $quiz_lulus,
        "layak" => $total > 0 && $jumlah_selesai >= $total && $quiz_lulus,
    ];
}

function cariSertifikat(mysqli $koneksi, $id_pengguna, $id_kursus)
{
    return ambilSatu(
        $koneksi,
        "SELECT * FROM sertifikat WHERE id_pengguna = ? AND id_kursus = ?",
        "ii",
        $id_pengguna,
        $id_kursus
    );
}
