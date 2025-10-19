import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_microservice_uts/model/model_pegawai.dart';
import 'page_tambah_pegawai.dart';
import 'page_edit_pegawai.dart';

class PageListPegawai extends StatefulWidget {
  const PageListPegawai({super.key});

  @override
  State<PageListPegawai> createState() => _PageListPegawaiState();
}

class _PageListPegawaiState extends State<PageListPegawai> {
  late Future<ModelListData> futurePegawai;

  @override
  void initState() {
    super.initState();
    futurePegawai = fetchPegawai();
  }

  // Fungsi GET
  Future<ModelListData> fetchPegawai() async {
    final response = await http.get(
      Uri.parse('http://192.168.18.65:8000/getPegawai.php'),
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data pegawai');
    }

    final data = json.decode(response.body);
    return ModelListData.fromJson(data);
  }

  // Fungsi DELETE
  Future<void> deletePegawai(String id) async {
    int idInt = int.tryParse(id) ?? 0;
    if (idInt == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID tidak valid')),
      );
      return;
    }

    final response = await http.post(
      Uri.parse('http://192.168.18.65:8000/deletePegawai.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': idInt}),
    );

    if (response.statusCode != 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus pegawai')),
      );
      return;
    }

    final data = json.decode(response.body);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(data['message'] ?? 'Gagal menghapus')),
    );

    setState(() {
      futurePegawai = fetchPegawai();
    });
  }

  void showDetailPegawai(Datum pegawai) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  pegawai.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              InfoRow(label: 'Jabatan', value: pegawai.position),
              InfoRow(label: 'No. Telepon', value: pegawai.phone),
              InfoRow(label: 'Email', value: pegawai.email),
              InfoRow(label: 'Alamat', value: pegawai.address),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> showDeleteConfirmation(String name) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Apakah Anda yakin ingin menghapus $name?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: const Text(
          'Daftar Pegawai',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4A90E2),
        elevation: 5,
        actions: [
          IconButton(
            tooltip: 'Tambah Pegawai',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PageTambahPegawai()),
              );
              setState(() {
                futurePegawai = fetchPegawai();
              });
            },
            icon: const Icon(Icons.add, size: 28),
          )
        ],
      ),
      body: FutureBuilder<ModelListData>(
        future: futurePegawai,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.data.isEmpty) {
            return const Center(
              child: Text(
                'Tidak ada data pegawai',
                style: TextStyle(color: Colors.black54, fontSize: 16),
              ),
            );
          }

          final pegawaiList = snapshot.data!.data;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: pegawaiList.length,
            itemBuilder: (context, index) {
              final pegawai = pegawaiList[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                shadowColor: Colors.blueAccent.withOpacity(0.2),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  leading: CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.blue.shade50,
                    child: Text(
                      pegawai.name.isNotEmpty
                          ? pegawai.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  title: Text(
                    pegawai.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Jabatan: ${pegawai.position}\nEmail: ${pegawai.email}',
                    style: const TextStyle(color: Colors.black54, height: 1.3),
                  ),
                  isThreeLine: true,
                  trailing: Wrap(
                    spacing: 0,
                    children: [
                      IconButton(
                        icon:
                            const Icon(Icons.info_outline, color: Colors.blue),
                        onPressed: () => showDetailPegawai(pegawai),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    PageEditPegawai(pegawai: pegawai)),
                          );
                          setState(() {
                            futurePegawai = fetchPegawai();
                          });
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final confirm =
                              await showDeleteConfirmation(pegawai.name);
                          if (confirm == true) {
                            deletePegawai(pegawai.id);
                          }
                        },
                      ),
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
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 120,
              child: Text(
                '$label:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              )),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
