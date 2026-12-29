<?php
require __DIR__ . '/../config/api.php';

endpoint('POST', function (mysqli $koneksi) {
    if (!isset($_POST['nama'], $_POST['email'], $_POST['kata_sandi'])) {
        throw new InputTidakValid("Data tidak lengkap");
    }

    $nama = $_POST['nama'];
    $email = $_POST['email'];
    $kata_sandi_hash = password_hash($_POST['kata_sandi'], PASSWORD_DEFAULT);

    $stmt = $koneksi->prepare(
        "INSERT INTO pengguna (nama, email, kata_sandi) VALUES (?, ?, ?)"
    );
    $stmt->bind_param("sss", $nama, $email, $kata_sandi_hash);

    try {
        $stmt->execute();
    } catch (mysqli_sql_exception $e) {
        if ($e->getCode() === 1062) {
            throw new InputTidakValid("Email sudah terdaftar");
        }
        throw $e;
    }

    sukses(null, "Registrasi berhasil");
});
