<?php
$koneksi = mysqli_connect("localhost", "root", "", "perguruan_tinggi");

$aksi = $_POST["aksi"] ?? "";

switch ($aksi) {

case "tampil":
    $sql = "SELECT * FROM peminjaman ORDER BY id DESC";
    $res = mysqli_query($koneksi, $sql);

    $data = [];
    while ($row = mysqli_fetch_assoc($res)) {
        $data[] = $row;
    }
    echo json_encode($data);
break;

case "simpan":
    $isbn = $_POST["isbn"];
    $nama = $_POST["nama_peminjam"];
    $tanggal = $_POST["tanggal_pinjam"];
    $jumlah = $_POST["jumlah"];

    $sql = "INSERT INTO peminjaman 
            (isbn, nama_peminjam, tanggal_pinjam, jumlah)
            VALUES 
            ('$isbn','$nama','$tanggal','$jumlah')";

    if (mysqli_query($koneksi, $sql)) {
        echo "berhasil";
    } else {
        echo mysqli_error($koneksi);
    }
break;

case "hapus":
    $id = $_POST["id"];
    mysqli_query($koneksi, "DELETE FROM peminjaman WHERE id='$id'");
    echo "berhasil";
break;

default:
    echo "aksi tidak dikenali";
}
?>
