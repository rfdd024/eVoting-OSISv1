import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'bilikpage.dart'; // Pastikan import halaman bilikpage

class LoginUserPage extends StatefulWidget {
  @override
  _LoginUserPageState createState() => _LoginUserPageState();
}

class _LoginUserPageState extends State<LoginUserPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nisnController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();
  bool _isLoading = false;

  Future<void> login() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final response = await http.post(
          Uri.parse('http://localhost/proflutter-evoting/login_user.php'), // Nama file sudah diperbarui
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'nisn': _nisnController.text,
            'token': _tokenController.text,
          }),
        );

        final responseData = jsonDecode(response.body);
        String title, message;

        if (response.statusCode == 200 && responseData['success'] == true) {
          title = 'Login Berhasil';
          message = responseData['message'];

          // Navigasi ke halaman bilikpage.dart setelah login berhasil
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => BilikPage()), // Navigasi ke BilikPage
          );
        } else {
          title = 'Login Gagal';
          message = responseData['message'] ?? 'Gagal menghubungi server';
        }

        _showAlertDialog(title, message);
      } catch (error) {
        _showAlertDialog('Kesalahan', 'Terjadi kesalahan saat menghubungi server: ${error.toString()}');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showAlertDialog(String title, String message) {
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
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login Pemilih'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            elevation: 5,
            child: Container(
              constraints: BoxConstraints(maxWidth: 400), // Responsive width
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildInputField(_nisnController, 'NISN', Icons.person),
                    _buildInputField(_tokenController, 'Token Pemilih', Icons.lock),
                    SizedBox(height: 20),
                    _isLoading
                        ? CircularProgressIndicator()
                        : ElevatedButton.icon(
                            onPressed: login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF003366),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: Icon(Icons.login),
                            label: Text('Login', style: TextStyle(fontSize: 16)),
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
          prefixIcon: Icon(icon, color: Color(0xFF003366)),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF003366)),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF003366)),
          ),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Silakan masukkan $label';
          }
          return null;
        },
      ),
    );
  }
}
