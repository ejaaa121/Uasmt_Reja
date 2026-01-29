import 'package:flutter/material.dart';
import 'dart:ui';
import 'globals.dart';
import 'databuku.dart';
import 'entri_buku.dart';
import 'peminjaman.dart'; // 🔥 HALAMAN PEMINJAMAN

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        scrollBehavior: MaterialScrollBehavior().copyWith(
          dragDevices: {
            PointerDeviceKind.mouse,
            PointerDeviceKind.touch,
            PointerDeviceKind.stylus,
            PointerDeviceKind.unknown,
          },
        ),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State createState() => HomeState();
}

class HomeState extends State<Home> {
  Future inisialisasi() async {
    await getIp().then((value) => ip = value);
  }

  @override
  void initState() {
    super.initState();
    inisialisasi();
  }

  @override
  Widget build(BuildContext context) {
    var buku = DataBuku();

    return Scaffold(
      appBar: AppBar(
        title: const Text("E-Library Buku"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [

          // 📋 MENU PEMINJAMAN
          IconButton(
            icon: const Icon(Icons.assignment),
            tooltip: "Peminjaman",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HalamanPeminjaman()),
              );
            },
          ),

          // ➕ TAMBAH BUKU
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Tambah buku",
            onPressed: () async {
              final pesan = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EntriBuku()),
              );
              if (pesan != null && context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(pesan)));
                setState(() {});
              }
            },
          ),

          // 🔄 REFRESH
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh",
            onPressed: () => setState(() {}),
          ),
        ],
      ),

      body: FutureBuilder(
        future: buku.tampil(context),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (daftarBuku.isEmpty) {
            return const Center(child: Text("Belum ada data buku"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: daftarBuku.length,
            itemBuilder: (_, i) {
              final b = daftarBuku[i];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [

                      // 📷 FOTO BUKU
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          "$urlGambar${b.isbn}.jpg?${DateTime.now().millisecondsSinceEpoch}",
                          width: 70,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 70,
                            height: 90,
                            color: Colors.grey[300],
                            child: const Icon(Icons.image, size: 40),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // 📚 INFO BUKU
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.judulBuku,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),

                            Text("Penulis: ${b.penulis}"),
                            Text("Penerbit: ${b.penerbit}"),
                            Text("Tahun: ${b.tahunTerbit}"),

                            const SizedBox(height: 4),
                            Text(
                              "Rak: ${b.rak} • Stok: ${b.stok}",
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),

                      // ✏ AKSI
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit,
                                color: Colors.orange),
                            onPressed: () async {
                              final pesan = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      EntriBuku(isbn: b.isbn),
                                ),
                              );
                              if (pesan != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(pesan)),
                                );
                                setState(() {});
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red),
                            onPressed: () => _hapus(context, b.isbn),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _hapus(BuildContext context, String isbn) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Buku"),
        content: Text("Hapus buku ISBN $isbn ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await DataBuku().hapus(context, isbn);
              if (context.mounted) {
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text("Hapus"),
          )
        ],
      ),
    );
  }
}

void main() => runApp(const MainApp());
