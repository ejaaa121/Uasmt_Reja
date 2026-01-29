import 'package:flutter/material.dart';
import 'peminjaman.dart';
import 'databuku.dart';

class EntriPeminjaman extends StatefulWidget {
  const EntriPeminjaman({super.key});

  @override
  State createState() => _EntriPeminjamanState();
}

class _EntriPeminjamanState extends State<EntriPeminjaman> {
  String isbn = "";
  String nama = "";
  String tanggal = "";
  String jumlah = "";

  final TextEditingController tanggalController =
      TextEditingController();

  Future pilihTanggal() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      String formatted =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";

      setState(() {
        tanggal = formatted;
        tanggalController.text = formatted;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Peminjaman"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField(
              decoration: const InputDecoration(labelText: "Pilih Buku"),
              items: daftarBuku
                  .map(
                    (b) => DropdownMenuItem(
                      value: b.isbn,
                      child: Text(b.judulBuku),
                    ),
                  )
                  .toList(),
              onChanged: (v) => isbn = v.toString(),
            ),

            TextField(
              decoration:
                  const InputDecoration(labelText: "Nama Peminjam"),
              onChanged: (v) => nama = v,
            ),

            TextField(
              controller: tanggalController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Tanggal Pinjam",
                suffixIcon: Icon(Icons.calendar_month),
              ),
              onTap: pilihTanggal,
            ),

            TextField(
              decoration: const InputDecoration(labelText: "Jumlah"),
              keyboardType: TextInputType.number,
              onChanged: (v) => jumlah = v,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                if (isbn.isEmpty ||
                    nama.isEmpty ||
                    tanggal.isEmpty ||
                    jumlah.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Lengkapi semua data"),
                    ),
                  );
                  return;
                }

                await Peminjaman.simpan(
                    context, isbn, nama, tanggal, jumlah);

                if (context.mounted) Navigator.pop(context);
              },
              child: const Text("Simpan"),
            )
          ],
        ),
      ),
    );
  }
}
