import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterUserPage extends StatefulWidget {
  @override
  _RegisterUserPageState createState() => _RegisterUserPageState();
}

class _RegisterUserPageState extends State<RegisterUserPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nisnController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  String? _selectedClass;
  String? _selectedDepartment;

  Future<void> register() async {
    final response = await http.post(
      Uri.parse('http://localhost/proflutter-evoting/register_user.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nisn': _nisnController.text,
        'nama_pemilih': _nameController.text,
        'kelas': _selectedClass,
        'jurusan': _selectedDepartment,
        'token': _tokenController.text,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      _showAlertDialog(
        responseData['status'] == 'success' ? 'Registrasi Berhasil' : 'Registrasi Gagal',
        responseData['message'],
        responseData['status'] == 'success',
      );
    } else {
      _showAlertDialog('Kesalahan', 'Gagal menghubungi server.', false);
    }
  }

  void _showAlertDialog(String title, String message, bool success) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
                if (success) {
                  Navigator.pushReplacementNamed(context, '/dashboard');
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: Text('Registrasi Pemilih'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            elevation: 5,
            child: Container(
              width: screenWidth > 600 ? 400 : screenWidth * 0.9,
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildInputField(_nisnController, 'NISN', Icons.person),
                    _buildInputField(_nameController, 'Nama Pemilih', Icons.person),
                    _buildDropdownField('Kelas', ['10', '11', '12'], (value) {
                      setState(() {
                        _selectedClass = value;
                      });
                    }),
                    _buildDropdownField('Jurusan', [
                      'AKL',
                      'DKV',
                      'MPLB',
                      'PM',
                      'PPLG',
                      'TJKT',
                      'ULP',
                      'AM'
                    ], (value) {
                      setState(() {
                        _selectedDepartment = value;
                      });
                    }),
                    _buildInputField(_tokenController, 'Token Pemilih', Icons.lock),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          register();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text('Daftar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Theme.of(context).primaryColor),
          ),
        ),
        validator: (value) {
          if (value!.isEmpty) {
            return 'Silakan masukkan $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdownField(String label, List<String> items, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Theme.of(context).primaryColor),
          ),
        ),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        validator: (value) {
          if (value == null) {
            return 'Silakan pilih $label';
          }
          return null;
        },
        onChanged: onChanged,
      ),
    );
  }
}
