import 'package:flutter/material.dart';
import '../controllers/jadwal_controller.dart';
import '../models/jadwal.dart';

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  final JadwalService _service = JadwalService();
  late Future<List<Jadwal>> _futureJadwal;

  @override
  void initState() {
    super.initState();
    _futureJadwal = _service.getJadwal();
  }

  void _refresh() {
    setState(() {
      _futureJadwal = _service.getJadwal();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showForm(BuildContext context, {Jadwal? jadwal}) {
    final isEdit = jadwal != null;
    final namaController =
        TextEditingController(text: jadwal?.namaMatakuliah ?? '');
    final tanggalController = TextEditingController(text: jadwal?.tanggal ?? '');
    final jamController = TextEditingController(text: jadwal?.jam ?? '');
    final ruanganController = TextEditingController(text: jadwal?.ruangan ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: InputDecoration(labelText: 'Nama Mata Kuliah'),
                ),
                TextField(
                  controller: tanggalController,
                  decoration:
                      InputDecoration(labelText: 'Tanggal (YYYY-MM-DD)'),
                ),
                TextField(
                  controller: jamController,
                  decoration: InputDecoration(labelText: 'Jam'),
                ),
                TextField(
                  controller: ruanganController,
                  decoration: InputDecoration(labelText: 'Ruangan'),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  child: Text(isEdit ? 'Update' : 'Simpan'),
                  onPressed: () async {
                    if (namaController.text.isEmpty ||
                        tanggalController.text.isEmpty ||
                        jamController.text.isEmpty ||
                        ruanganController.text.isEmpty) {
                      _showMessage('Semua kolom wajib diisi');
                      return;
                    }
                    final newJadwal = Jadwal(
                      id: isEdit ? jadwal.id : null,
                      namaMatakuliah: namaController.text,
                      tanggal: tanggalController.text,
                      jam: jamController.text,
                      ruangan: ruanganController.text,
                    );
                    try {
                      if (isEdit) {
                        await _service.updateJadwal(jadwal.id!, newJadwal);
                      } else {
                        await _service.createJadwal(newJadwal);
                      }
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                      }
                      _refresh();
                    } catch (e) {
                      _showMessage('Gagal menyimpan: $e');
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _deleteJadwal(int id) async {
    try {
      await _service.deleteJadwal(id);
      _refresh();
    } catch (e) {
      _showMessage('Gagal menghapus: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Jadwal')),
      body: FutureBuilder<List<Jadwal>>(
        future: _futureJadwal,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Data Jadwal Kosong'));
          }

          final jadwalList = snapshot.data!;
          return ListView.builder(
            itemCount: jadwalList.length,
            itemBuilder: (context, index) {
              final jadwal = jadwalList[index];
              return ListTile(
                title: Text(jadwal.namaMatakuliah),
                subtitle: Text(
                    '${jadwal.tanggal} - ${jadwal.jam} (${jadwal.ruangan})'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () => _showForm(context, jadwal: jadwal),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => _deleteJadwal(jadwal.id!),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => _showForm(context),
      ),
    );
  }
}