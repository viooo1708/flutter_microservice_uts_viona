import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../model/model_pegawai.dart';

class PageEditPegawai extends StatefulWidget {
  final Datum pegawai;
  const PageEditPegawai({super.key, required this.pegawai});

  @override
  State<PageEditPegawai> createState() => _PageEditPegawaiState();
}

class _PageEditPegawaiState extends State<PageEditPegawai> {
  late TextEditingController nameCtrl;
  late TextEditingController positionCtrl;
  late TextEditingController phoneCtrl;
  late TextEditingController emailCtrl;
  late TextEditingController addressCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.pegawai.name);
    positionCtrl = TextEditingController(text: widget.pegawai.position);
    phoneCtrl = TextEditingController(text: widget.pegawai.phone);
    emailCtrl = TextEditingController(text: widget.pegawai.email);
    addressCtrl = TextEditingController(text: widget.pegawai.address);
  }

  Future<void> updatePegawai() async {
    try {
      final url = Uri.parse('http://192.168.18.65:8000/editPegawai.php');

      final bodyData = jsonEncode({
        'id': widget.pegawai.id.toString(),
        'name': nameCtrl.text,
        'position': positionCtrl.text,
        'phone': phoneCtrl.text,
        'email': emailCtrl.text,
        'address': addressCtrl.text,
      });

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: bodyData,
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Gagal memperbarui data')),
        );

        if (data['isSuccess'] == true) {
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal terhubung ke server')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: const Text(
          'Edit Pegawai',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4A90E2),
        elevation: 4,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            shadowColor: Colors.blueAccent.withOpacity(0.2),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.edit, size: 70, color: Colors.blueAccent),
                  const SizedBox(height: 16),
                  const Text(
                    'Edit Data Pegawai',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  ),
                  const SizedBox(height: 24),
                  buildTextField('Nama Pegawai', Icons.person, nameCtrl),
                  const SizedBox(height: 16),
                  buildTextField('Jabatan', Icons.work, positionCtrl),
                  const SizedBox(height: 16),
                  buildTextField(
                    'No. Telepon',
                    Icons.phone,
                    phoneCtrl,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  buildTextField(
                    'Email',
                    Icons.email,
                    emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  buildTextField('Alamat', Icons.home, addressCtrl),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: const Text(
                        'Simpan Perubahan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 5,
                      ),
                      onPressed: updatePegawai,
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
