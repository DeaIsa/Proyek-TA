import 'package:flutter/material.dart';
import '../components/app_header.dart';
import '../components/app_footer.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  // Data Profil
  String _firstName = "Risa";
  String _lastName = "Anggraini";
  String _email = "risa.anggraini@email.com";
  String _phone = "+62 812 3456 7890";
  int _day = 15;
  String _month = "Desember";
  int _year = 1995;
  String _gender = "Perempuan";

  // Daftar bulan
  final List<String> months = [
    "Januari", "Februari", "Maret", "April", "Mei", "Juni",
    "Juli", "Agustus", "September", "Oktober", "November", "Desember"
  ];

  // Daftar gender
  final List<String> genders = ["Laki-laki", "Perempuan", "Lainnya"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(title: "Profil"),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Foto Profil
                  Center(
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundImage: AssetImage('assets/profil.png'), 
                        ),
                        GestureDetector(
                          onTap: () {
                            // Implementasi ganti foto
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Fitur ganti foto belum diimplementasikan")),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                            ),
                            child: Icon(Icons.camera_alt, size: 20, color: Colors.grey[700]),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),

                  // Nama Depan
                  TextFormField(
                    initialValue: _firstName,
                    decoration: InputDecoration(
                      labelText: 'Nama Depan',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() => _firstName = value),
                  ),
                  SizedBox(height: 16),

                  // Nama Belakang
                  TextFormField(
                    initialValue: _lastName,
                    decoration: InputDecoration(
                      labelText: 'Nama Belakang',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() => _lastName = value),
                  ),
                  SizedBox(height: 16),

                  // Email
                  TextFormField(
                    initialValue: _email,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (value) => setState(() => _email = value),
                  ),
                  SizedBox(height: 16),

                  // Nomor Telepon
                  TextFormField(
                    initialValue: _phone,
                    decoration: InputDecoration(
                      labelText: 'Nomor Telepon',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    onChanged: (value) => setState(() => _phone = value),
                  ),
                  SizedBox(height: 16),

                  // Tanggal Lahir
                  Text('Tanggal Lahir', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _day,
                          items: List.generate(31, (i) => i + 1)
                              .map((day) => DropdownMenuItem<int>(
                                    value: day,
                                    child: Text(day.toString()),
                                  ))
                              .toList(),
                          onChanged: (value) => setState(() => _day = value!),
                          decoration: InputDecoration(border: OutlineInputBorder()),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _month,
                          items: months.map((m) => DropdownMenuItem<String>(
                                value: m,
                                child: Text(m),
                              )).toList(),
                          onChanged: (value) => setState(() => _month = value!),
                          decoration: InputDecoration(border: OutlineInputBorder()),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _year,
                          items: List.generate(100, (i) => DateTime.now().year - i)
                              .map((y) => DropdownMenuItem<int>(
                                    value: y,
                                    child: Text(y.toString()),
                                  ))
                              .toList(),
                          onChanged: (value) => setState(() => _year = value!),
                          decoration: InputDecoration(border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  // Jenis Kelamin
                  Text('Jenis Kelamin', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _gender,
                    items: genders.map((g) => DropdownMenuItem<String>(
                          value: g,
                          child: Text(g),
                        )).toList(),
                    onChanged: (value) => setState(() => _gender = value!),
                    decoration: InputDecoration(border: OutlineInputBorder()),
                  ),
                  SizedBox(height: 30),

                  // Tombol Simpan
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Perubahan berhasil disimpan')),
                        );
                        // Di sini bisa ditambahkan logika update ke backend
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF006400),
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Simpan Perubahan',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppFooter(
        selectedIndex: 2, // Karena ini halaman profil → sesuai dengan tab "Pengaturan"
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushNamed(context, '/notifications');
              break;
            case 1:
              Navigator.pushNamed(context, '/home');
              break;
            case 2:
              // Sudah di halaman profil/pengaturan
              break;
          }
        },
      ),
    );
  }
}