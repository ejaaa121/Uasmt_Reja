import "package:flutter/services.dart";

Future getIp() async => await rootBundle.loadString("assets/ip.txt"); 
late String ip;
final urlApi="http://$ip/UAS_MT/data_buku.php";
final urlPeminjaman = "http://$ip/UAS_MT/peminjaman.php";
final urlGambar = "http://$ip/UAS_MT/foto_buku/";