import "dart:typed_data";
import "dart:convert";
import "package:http/http.dart";
import "globals.dart";
import "package:flutter/material.dart";

var daftarBuku = <DataBuku>[];
var daftarFoto = <Uint8List>[];

class DataBuku {
  String isbn;
  String judulBuku;
  String penulis;
  String penerbit;
  int tahunTerbit;
  String rak;
  int stok;
  String foto;

  DataBuku({
    this.isbn = "",
    this.judulBuku = "",
    this.penulis = "",
    this.penerbit = "",
    this.tahunTerbit = 0,
    this.rak = "",
    this.stok = 0,
    this.foto = "",
  });

  factory DataBuku.fromJson(Map json) => DataBuku(
        isbn: json["isbn"],
        judulBuku: json["judul_buku"],
        penulis: json["penulis"],
        penerbit: json["penerbit"],
        tahunTerbit: int.parse(json["tahun_terbit"]),
        rak: json["rak"],
        stok: int.parse(json["stok"]),
      );

  Future ambilByteFoto(BuildContext context, String isbn) async {
    final response = await get(Uri.parse("$urlGambar$isbn.jpg"));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal memuat foto buku [$isbn]: \n${response.body}"),
        ),
      );
    }
  }

  Future tampil(BuildContext context) async {
    await getIp().then((value) => ip = value);

    final response =
        await post(Uri.parse(urlApi), body: {"aksi": "tampil"});

    daftarBuku.clear();
    daftarFoto.clear();

    if (response.statusCode == 200) {
      List data = json.decode(response.body);

      for (var item in data) {
        var buku = DataBuku.fromJson(item);
        daftarBuku.add(buku);
        daftarFoto.add(await ambilByteFoto(context, buku.isbn));
      }

      return daftarBuku;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal memuat data buku:\n${response.body}"),
        ),
      );
    }
  }

  Future simpan(BuildContext context, String strFoto) async {
    await getIp().then((value) => ip = value);

    final response = await post(
      Uri.parse(urlApi),
      body: {
        "aksi": "simpan",
        "isbn": isbn,
        "judul_buku": judulBuku,
        "penulis": penulis,
        "penerbit": penerbit,
        "tahun_terbit": "$tahunTerbit",
        "rak": rak,
        "stok": "$stok",
        "foto": strFoto,
      },
    );

    if (response.statusCode == 200) {
      return "Data buku ${response.body} disimpan";
    } else {
      return "Data buku gagal disimpan : ${response.body}";
    }
  }

  Future ubah(
      BuildContext context, String varIsbn, String strFoto) async {
    final response = await post(
      Uri.parse(urlApi),
      body: {
        "aksi": "ubah",
        "isbn": varIsbn,
        "judul_buku": judulBuku,
        "penulis": penulis,
        "penerbit": penerbit,
        "tahun_terbit": "$tahunTerbit",
        "rak": rak,
        "stok": "$stok",
        "foto": strFoto,
      },
    );

    if (response.statusCode == 200) {
      return "Data buku [$varIsbn] ${response.body} diubah";
    } else {
      return "Data buku [$varIsbn] gagal diubah: ${response.body}";
    }
  }

  Future hapus(BuildContext context, String varIsbn) async {
    final response = await post(
      Uri.parse(urlApi),
      body: {"aksi": "hapus", "isbn": varIsbn},
    );

    if (response.statusCode == 200) {
      return "Data buku [$varIsbn] ${response.body} dihapus";
    } else {
      return "Data buku [$varIsbn] gagal dihapus: ${response.body}";
    }
  }
}
