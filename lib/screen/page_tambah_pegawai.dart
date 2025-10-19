import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_microservice_uts/screen/page_list_pegawai.dart';

class PageTambahPegawai extends StatefulWidget {
  const PageTambahPegawai({super.key});

  @override
  State<PageTambahPegawai> createState() => _PageTambahPegawaiState();
}

class _PageTambahPegawaiState extends State<PageTambahPegawai> {
  final namaCtrl = TextEditingController();
  final jabatanCtrl = TextEditingController();
  final alamatCtrl = TextEditingController();
  final noTeleponCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  bool _isLoading = false;

  Future<void> simpanPegawai() async {
    if (namaCtrl.text.isEmpty ||
        jabatanCtrl.text.isEmpty ||
        alamatCtrl.text.isEmpty ||
        noTeleponCtrl.text.isEmpty ||
        emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi!')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://192.168.18.65:8000/addPegawai.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': namaCtrl.text,
          'position': jabatanCtrl.text,
          'address': alamatCtrl.text,
          'phone': noTeleponCtrl.text,
          'email': emailCtrl.text,
        }),
      );

      setState(() => _isLoading = false);

      final data = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'] ?? 'Gagal menambah pegawai')),
      );

      if (data['isSuccess'] == true) {
        Navigator.pop(context, true); // kembali ke list dan refresh
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Widget buildTextField(
    String label,
    IconData icon,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.blueAccent),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.blueAccent),
        filled: true,
        fillColor: Colors.blue.shade50.withOpacity(0.3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: const Text(
          'Tambah Pegawai',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4A90E2),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.person_add_alt_1, size: 70, color: Colors.blueAccent),
                  const SizedBox(height: 16),
                  buildTextField('Nama Pegawai', Icons.person_outline, namaCtrl),
                  const SizedBox(height: 12),
                  buildTextField('Jabatan', Icons.work_outline, jabatanCtrl),
                  const SizedBox(height: 12),
                  buildTextField('Alamat', Icons.home, alamatCtrl),
                  const SizedBox(height: 12),
                  buildTextField(
                    'No. Telepon',
                    Icons.phone,
                    noTeleponCtrl,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  buildTextField(
                    'Email',
                    Icons.email,
                    emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Simpan Data',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _isLoading ? null : simpanPegawai,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
