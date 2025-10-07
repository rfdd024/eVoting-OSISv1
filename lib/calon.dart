import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class Calon extends StatefulWidget {
  @override
  _CalonState createState() => _CalonState();
}

class _CalonState extends State<Calon> {
  final _formKey = GlobalKey<FormState>();
  String? candidate1Name, candidate1Class, candidate1Major, candidate1NIS;
  String? candidate2Name, candidate2Class, candidate2Major, candidate2NIS;
  String? pairNumber;
  File? _image;

  // Fungsi untuk mengambil gambar dari galeri
  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  // Fungsi untuk melakukan operasi Create Candidate
  Future<void> createCandidate() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      var request = http.MultipartRequest('POST', Uri.parse('http://localhost/proflutter-evoting/create_candidate.php'));
      request.fields['candidate1_name'] = candidate1Name!;
      request.fields['candidate1_class'] = candidate1Class!;
      request.fields['candidate1_major'] = candidate1Major!;
      request.fields['candidate1_nis'] = candidate1NIS!;
      request.fields['candidate2_name'] = candidate2Name!;
      request.fields['candidate2_class'] = candidate2Class!;
      request.fields['candidate2_major'] = candidate2Major!;
      request.fields['candidate2_nis'] = candidate2NIS!;
      request.fields['pair_number'] = pairNumber!;

      // Menambahkan file gambar jika ada
      if (_image != null) {
        request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
      }

      var response = await request.send();
      if (response.statusCode == 200) {
        print('Candidate Created');
      } else {
        print('Failed to Create Candidate');
      }
    }
  }

  // Fungsi untuk mendapatkan daftar candidates
  Future<List> getCandidates() async {
    final response = await http.get(Uri.parse('http://localhost/proflutter-evoting/get_candidates.php'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load candidates');
    }
  }

  // Fungsi untuk memperbarui candidate berdasarkan ID
  Future<void> updateCandidate(int id) async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      var request = http.MultipartRequest('POST', Uri.parse('http://localhost/proflutter-evoting/update_candidate.php'));
      request.fields['id'] = id.toString();
      request.fields['candidate1_name'] = candidate1Name!;
      request.fields['candidate1_class'] = candidate1Class!;
      request.fields['candidate1_major'] = candidate1Major!;
      request.fields['candidate1_nis'] = candidate1NIS!;
      request.fields['candidate2_name'] = candidate2Name!;
      request.fields['candidate2_class'] = candidate2Class!;
      request.fields['candidate2_major'] = candidate2Major!;
      request.fields['candidate2_nis'] = candidate2NIS!;
      request.fields['pair_number'] = pairNumber!;

      if (_image != null) {
        request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
      }

      var response = await request.send();
      if (response.statusCode == 200) {
        print('Candidate Updated');
      } else {
        print('Failed to Update Candidate');
      }
    }
  }

  // Fungsi untuk menghapus candidate
  Future<void> deleteCandidate(int id) async {
    final response = await http.post(
      Uri.parse('http://localhost/proflutter-evoting/delete_candidate.php'),
      body: {'id': id.toString()},
    );

    if (response.statusCode == 200) {
      print('Candidate Deleted');
    } else {
      print('Failed to Delete Candidate');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('CRUD Paslon'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Nama Kandidat 1'),
                onSaved: (value) => candidate1Name = value,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Kelas Kandidat 1'),
                onSaved: (value) => candidate1Class = value,
              ),
              // Tambahkan form lainnya seperti candidate1_major, candidate2_name, dll.
              ElevatedButton(
                onPressed: _pickImage,
                child: Text('Upload Image'),
              ),
              ElevatedButton(
                onPressed: createCandidate,
                child: Text('Create Candidate'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
