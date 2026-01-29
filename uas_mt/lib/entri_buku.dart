import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'dart:convert';
import 'globals.dart';
import 'databuku.dart';

late String isbnEdit;

class EntriBuku extends StatefulWidget {
  final String? isbn;

  EntriBuku({super.key, this.isbn}) {
    isbnEdit = isbn ?? '';
  }

  @override
  State<EntriBuku> createState() => EntriBukuState();
}

class EntriBukuState extends State<EntriBuku> {
  final ImagePicker picker = ImagePicker();
  Uint8List? gambarFoto;

  late var bukuEdit =
      daftarBuku.firstWhere((buku) => buku.isbn == isbnEdit,
          orElse: () => DataBuku(
                isbn: '',
                judulBuku: '',
                penulis: '',
                penerbit: '',
                tahunTerbit: 0,
                rak: '',
                stok: 0,
              ));

  final modeEdit = isbnEdit.isNotEmpty;

  late var isbn = !modeEdit ? '' : bukuEdit.isbn;
  late var judulBuku = !modeEdit ? '' : bukuEdit.judulBuku;
  late var penulis = !modeEdit ? '' : bukuEdit.penulis;
  late var penerbit = !modeEdit ? '' : bukuEdit.penerbit;
  late var tahunTerbit = !modeEdit ? 0 : bukuEdit.tahunTerbit;
  late var rak = !modeEdit ? '' : bukuEdit.rak;
  late var stok = !modeEdit ? 0 : bukuEdit.stok;
  late var strFoto = '';

  late var ctrlTahun =
      TextEditingController(text: modeEdit ? '$tahunTerbit' : '');
  late var ctrlStok =
      TextEditingController(text: modeEdit ? '$stok' : '');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(modeEdit ? 'Edit Data Buku' : 'Entri Data Buku'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [

            TextFormField(
              initialValue: isbn,
              readOnly: modeEdit,
              decoration: const InputDecoration(labelText: 'ISBN'),
              onChanged: (text) => setState(() => isbn = text),
            ),

            TextFormField(
              initialValue: judulBuku,
              decoration: const InputDecoration(labelText: 'Judul Buku'),
              onChanged: (text) => setState(() => judulBuku = text),
            ),

            TextFormField(
              initialValue: penulis,
              decoration: const InputDecoration(labelText: 'Penulis'),
              onChanged: (text) => setState(() => penulis = text),
            ),

            TextFormField(
              initialValue: penerbit,
              decoration: const InputDecoration(labelText: 'Penerbit'),
              onChanged: (text) => setState(() => penerbit = text),
            ),

            TextFormField(
              controller: ctrlTahun,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Tahun Terbit'),
              onChanged: (text) =>
                  setState(() => tahunTerbit = int.parse(text)),
            ),

            TextFormField(
              initialValue: rak,
              decoration: const InputDecoration(labelText: 'Rak'),
              onChanged: (text) => setState(() => rak = text),
            ),

            TextFormField(
              controller: ctrlStok,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
              onChanged: (text) =>
                  setState(() => stok = int.parse(text)),
            ),

            const SizedBox(height: 10),

            switch (null) {
              _ when gambarFoto != null =>
                Image.memory(gambarFoto!, width: 210, height: 180),
              _ when modeEdit =>
                Image.network('$urlGambar$isbnEdit.jpg',
                    width: 210, height: 180),
              _ =>
                const SizedBox(
                  width: 210,
                  height: 180,
                  child: Center(child: Text('Tidak ada foto')),
                ),
            },

            const SizedBox(height: 10),

            ElevatedButton(
              child: const Text('Cari Foto Sampul...'),
              onPressed: () async {
                if (!kIsWeb) {
                  final XFile? image =
                      await picker.pickImage(source: ImageSource.gallery);
                  if (image != null) {
                    var imgFile = File(image.path);
                    var imgBytes = await imgFile.readAsBytes();
                    setState(() {
                      gambarFoto = imgBytes;
                      strFoto = base64Encode(imgBytes);
                    });
                  }
                } else {
                  final image = await FilePicker.platform.pickFiles(
                    type: FileType.image,
                  );
                  if (image != null) {
                    var imgBytes = image.files.first.bytes!;
                    setState(() {
                      gambarFoto = imgBytes;
                      strFoto = base64Encode(imgBytes);
                    });
                  }
                }
              },
            ),

            ElevatedButton(
              style: ButtonStyle(
                backgroundColor:
                    WidgetStateProperty.all(Colors.purple),
                foregroundColor:
                    WidgetStateProperty.all(Colors.white),
              ),
              child: Text(modeEdit ? 'Ubah' : 'Simpan'),
              onPressed: () async {
                if (isbn.isNotEmpty &&
                    judulBuku.isNotEmpty &&
                    penulis.isNotEmpty &&
                    penerbit.isNotEmpty &&
                    ctrlTahun.text.isNotEmpty &&
                    rak.isNotEmpty &&
                    ctrlStok.text.isNotEmpty) {

                  var buku = DataBuku(
                    isbn: isbn,
                    judulBuku: judulBuku,
                    penulis: penulis,
                    penerbit: penerbit,
                    tahunTerbit: tahunTerbit,
                    rak: rak,
                    stok: stok,
                  );

                  // Tetap pertahankan foto lama kalau tidak pilih baru
                  if (modeEdit && strFoto.isEmpty) {
                    strFoto = base64Encode(
                      await bukuEdit.ambilByteFoto(context, isbn),
                    );
                  }

                  Navigator.of(context).pop(
                    !modeEdit
                        ? buku.simpan(context, strFoto)
                        : buku.ubah(context, isbnEdit, strFoto),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data buku belum lengkap'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
