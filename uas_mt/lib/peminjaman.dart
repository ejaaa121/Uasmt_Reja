import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'globals.dart';
import 'entri_peminjaman.dart';

class Peminjaman {
  String id;
  String isbn;
  String namaPeminjam;
  String tanggalPinjam;
  String jumlah;

  Peminjaman({
    this.id = "",
    this.isbn = "",
    this.namaPeminjam = "",
    this.tanggalPinjam = "",
    this.jumlah = "",
  });

  factory Peminjaman.fromJson(Map json) => Peminjaman(
        id: json["id"],
        isbn: json["isbn"],
        namaPeminjam: json["nama_peminjam"],
        tanggalPinjam: json["tanggal_pinjam"],
        jumlah: json["jumlah"],
      );

  static List<Peminjaman> daftar = [];

  static Future tampil(BuildContext context) async {
    final response = await post(
      Uri.parse(urlPeminjaman),
      body: {"aksi": "tampil"},
    );

    daftar.clear();

    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      for (var item in data) {
        daftar.add(Peminjaman.fromJson(item));
      }
    }
  }

  static Future simpan(
    BuildContext context,
    String isbn,
    String nama,
    String tanggal,
    String jumlah,
  ) async {
    return await post(
      Uri.parse(urlPeminjaman),
      body: {
        "aksi": "simpan",
        "isbn": isbn,
        "nama_peminjam": nama,
        "tanggal_pinjam": tanggal,
        "jumlah": jumlah,
      },
    );
  }

  static Future hapus(BuildContext context, String id) async {
    return await post(
      Uri.parse(urlPeminjaman),
      body: {
        "aksi": "hapus",
        "id": id,
      },
    );
  }
}

class HalamanPeminjaman extends StatefulWidget {
  const HalamanPeminjaman({super.key});

  @override
  State createState() => _HalamanPeminjamanState();
}

class _HalamanPeminjamanState extends State<HalamanPeminjaman> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Peminjaman"),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EntriPeminjaman(),
                ),
              );
              setState(() {});
            },
          )
        ],
      ),
      body: FutureBuilder(
        future: Peminjaman.tampil(context),
        builder: (_, __) {
          if (Peminjaman.daftar.isEmpty) {
            return const Center(child: Text("Belum ada peminjaman"));
          }

          return ListView.builder(
            itemCount: Peminjaman.daftar.length,
            itemBuilder: (_, i) {
              final p = Peminjaman.daftar[i];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const Icon(Icons.book),
                  title: Text(p.namaPeminjam),
                  subtitle: Text(
                    "ISBN: ${p.isbn}\nTanggal: ${p.tanggalPinjam}\nJumlah: ${p.jumlah}",
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await Peminjaman.hapus(context, p.id);
                      setState(() {});
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
