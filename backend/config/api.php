<?php
// Kerangka bersama endpoint: header JSON, koneksi database, dan penanganan error.

// Kesalahan input yang pesannya aman ditampilkan ke pengguna
class InputTidakValid extends Exception {}

function kirim(array $data)
{
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
}

function sukses($data = null, $pesan = "Berhasil")
{
    kirim(["status" => "sukses", "pesan" => $pesan, "data" => $data]);
}

function gagal($pesan)
{
    kirim(["status" => "gagal", "pesan" => $pesan]);
}

// Ambil bilangan bulat positif dari $_GET atau $_POST
function wajibId(array $sumber, $nama)
{
    $nilai = filter_var($sumber[$nama] ?? null, FILTER_VALIDATE_INT, ["options" => ["min_range" => 1]]);
    if ($nilai === false) {
        throw new InputTidakValid("Parameter $nama tidak valid");
    }
    return $nilai;
}

// Jalankan query dengan parameter dan kembalikan statement-nya
function jalankan(mysqli $koneksi, $sql, $tipe = "", ...$nilai)
{
    $stmt = $koneksi->prepare($sql);
    if ($tipe !== "") {
        $stmt->bind_param($tipe, ...$nilai);
    }
    $stmt->execute();
    return $stmt;
}

function ambilSemua(mysqli $koneksi, $sql, $tipe = "", ...$nilai)
{
    $hasil = jalankan($koneksi, $sql, $tipe, ...$nilai)->get_result();
    $data = [];
    while ($baris = $hasil->fetch_assoc()) {
        $data[] = $baris;
    }
    return $data;
}

function ambilSatu(mysqli $koneksi, $sql, $tipe = "", ...$nilai)
{
    $data = ambilSemua($koneksi, $sql, $tipe, ...$nilai);
    return $data[0] ?? null;
}

function endpoint($metode, callable $proses)
{
    ini_set('display_errors', '0');
    header('Content-Type: application/json; charset=utf-8');
    header('Access-Control-Allow-Origin: *');
    header("Access-Control-Allow-Methods: $metode, OPTIONS");
    header('Access-Control-Allow-Headers: Content-Type');

    if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
        return;
    }
    if ($_SERVER['REQUEST_METHOD'] !== $metode) {
        http_response_code(405);
        gagal("Gunakan metode $metode");
        return;
    }

    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    try {
        include __DIR__ . '/database.php';
        $koneksi->set_charset('utf8mb4');
        $proses($koneksi);
    } catch (InputTidakValid $e) {
        gagal($e->getMessage());
    } catch (Throwable $e) {
        error_log($e->getMessage());
        gagal("Terjadi kesalahan pada server");
    }
}
