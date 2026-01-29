<?php
$koneksi = mysqli_connect("localhost", "root", "", "perguruan_tinggi");

if (!$koneksi) {
    die("Koneksi gagal: " . mysqli_connect_error());
}

$aksi = $_POST["aksi"] ?? "";

$folderFoto = "foto_buku";

// otomatis buat folder foto
if (!file_exists($folderFoto)) {
    mkdir($folderFoto, 0777, true);
}

// =====================
// AMBIL DATA UMUM
// =====================

if ($aksi != "tampil") {
    $isbn = $_POST["isbn"] ?? "";

    if ($aksi != "hapus") {
        $judul_buku   = $_POST["judul_buku"] ?? "";
        $penulis      = $_POST["penulis"] ?? "";
        $penerbit     = $_POST["penerbit"] ?? "";
        $tahun_terbit = $_POST["tahun_terbit"] ?? "";
        $rak          = $_POST["rak"] ?? "";
        $stok         = $_POST["stok"] ?? "";
        $foto         = $_POST["foto"] ?? "";
    }
}

// =====================
// PROSES AKSI
// =====================

switch ($aksi) {

case "tampil":

    $sql = "SELECT * FROM databuku ORDER BY judul_buku";
    $result = mysqli_query($koneksi, $sql);

    $data = [];

    while ($row = mysqli_fetch_assoc($result)) {
        $data[] = $row;
    }

    echo json_encode($data);
break;





case "simpan":

    $namaFoto = $isbn . ".jpg";

    $sql = "INSERT INTO databuku 
    (isbn, judul_buku, penulis, penerbit, tahun_terbit, rak, stok, foto)
    VALUES
    ('$isbn','$judul_buku','$penulis','$penerbit','$tahun_terbit','$rak','$stok','$namaFoto')";

    $result = mysqli_query($koneksi, $sql);

    if ($result) {

        if ($foto != "") {
            file_put_contents("$folderFoto/$namaFoto", base64_decode($foto));
        }

        echo "berhasil";

    } else {
        echo mysqli_error($koneksi);
    }

break;





case "ubah":

    $namaFoto = $isbn . ".jpg";

    $sql = "UPDATE databuku SET
        judul_buku='$judul_buku',
        penulis='$penulis',
        penerbit='$penerbit',
        tahun_terbit='$tahun_terbit',
        rak='$rak',
        stok='$stok',
        foto='$namaFoto'
    WHERE isbn='$isbn'";

    $result = mysqli_query($koneksi, $sql);

    if ($result) {

        if ($foto != "") {
            file_put_contents("$folderFoto/$namaFoto", base64_decode($foto));
        }

        echo "berhasil";

    } else {
        echo mysqli_error($koneksi);
    }

break;





case "hapus":

    $sql = "DELETE FROM databuku WHERE isbn='$isbn'";
    $result = mysqli_query($koneksi, $sql);

    if ($result) {

        $file = "$folderFoto/$isbn.jpg";
        if (file_exists($file)) unlink($file);

        echo "berhasil";

    } else {
        echo mysqli_error($koneksi);
    }

break;

default:
    echo "Aksi tidak dikenal";
break;

}

?>