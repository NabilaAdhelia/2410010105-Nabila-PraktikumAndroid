import 'package:flutter/material.dart';
import '../controllers/matakuliah_controller.dart';
import '../models/mata_kuliah.dart';

class MatakuliahView extends StatefulWidget {
  const MatakuliahView({super.key});

  @override
  State<MatakuliahView> createState() => _MataKuliahListState();
}

class _MataKuliahListState extends State<MatakuliahView> {
  late Future<List<MataKuliah>> futureMataKuliah;

  @override
  void initState() {
    super.initState();
    futureMataKuliah = ApiService().fetchMataKuliah();
  }

  void _refresh() {
    setState(() {
      futureMataKuliah = ApiService().fetchMataKuliah();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showForm(BuildContext context, {MataKuliah? mataKuliah}) {
    final kodeController = TextEditingController(text: mataKuliah?.kode);
    final matakuliahController =
        TextEditingController(text: mataKuliah?.matakuliah);
    final sksController = TextEditingController(
        text: mataKuliah != null ? mataKuliah.sks.toString() : '');
    final semesterController = TextEditingController(
        text: mataKuliah != null ? mataKuliah.semester.toString() : '');

    return showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
              mataKuliah == null ? 'Tambah Mata Kuliah' : 'Ubah Mata Kuliah'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: kodeController,
                  decoration: InputDecoration(labelText: 'Kode'),
                ),
                TextField(
                  controller: matakuliahController,
                  decoration: InputDecoration(labelText: 'Nama Mata Kuliah'),
                ),
                TextField(
                  controller: sksController,
                  decoration: InputDecoration(labelText: 'SKS'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: semesterController,
                  decoration: InputDecoration(labelText: 'Semester'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final sks = int.tryParse(sksController.text);
                final semester = int.tryParse(semesterController.text);
                if (kodeController.text.isEmpty ||
                    matakuliahController.text.isEmpty ||
                    sks == null ||
                    semester == null) {
                  _showMessage('Semua kolom wajib diisi (SKS dan Semester angka)');
                  return;
                }
                try {
                  if (mataKuliah == null) {
                    await ApiService().createMataKuliah(MataKuliah(
                      id: 0,
                      kode: kodeController.text,
                      matakuliah: matakuliahController.text,
                      sks: sks,
                      semester: semester,
                    ));
                  } else {
                    await ApiService().updateMataKuliah(
                        mataKuliah.id,
                        MataKuliah(
                          id: mataKuliah.id,
                          kode: kodeController.text,
                          matakuliah: matakuliahController.text,
                          sks: sks,
                          semester: semester,
                        ));
                  }
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  _refresh();
                } catch (e) {
                  _showMessage('Gagal menyimpan: $e');
                }
              },
              child: Text(mataKuliah == null ? 'Tambah' : 'Ubah'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text('Batal'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteMataKuliah(int id) async {
    try {
      await ApiService().deleteMataKuliah(id);
      _refresh();
    } catch (e) {
      _showMessage('Gagal menghapus: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mata Kuliah'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => _showForm(context),
          ),
        ],
      ),
      body: FutureBuilder<List<MataKuliah>>(
        future: futureMataKuliah,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Data Mata Kuliah Kosong'));
          }

          List<MataKuliah> mataKuliahs = snapshot.data!;
          return ListView.builder(
            itemCount: mataKuliahs.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(mataKuliahs[index].matakuliah),
                subtitle: Text(
                    'Kode: ${mataKuliahs[index].kode}, SKS: ${mataKuliahs[index].sks}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () =>
                          _showForm(context, mataKuliah: mataKuliahs[index]),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () {
                        _deleteMataKuliah(mataKuliahs[index].id);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}