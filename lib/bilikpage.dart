import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class BilikPage extends StatefulWidget {
  @override
  _BilikPageState createState() => _BilikPageState();
}

class _BilikPageState extends State<BilikPage> {
  List<dynamic> votingResults = [];
  int? selectedNumber;

  @override
  void initState() {
    super.initState();
    fetchVotingResults();
  }

  Future<void> fetchVotingResults() async {
    final response = await http.get(Uri.parse('http://localhost/get_voting_results.php'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        votingResults = data;
      });
    } else {
      print('Gagal memuat data voting');
    }
  }

  void _onCardTap(int index) {
    setState(() {
      // Hanya satu pilihan yang diperbolehkan
      selectedNumber = index;
    });
  }

  Future<void> _onSend() async {
    if (selectedNumber == null) {
      // Tampilkan dialog jika belum ada pilihan
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Pilih Kandidat'),
            content: Text('Silakan pilih satu kandidat sebelum mengirim.'), 
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('OK'),
              ),
            ],
          );
        },
      );
      return;
    }

    // Tampilkan dialog konfirmasi
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Konfirmasi'),
          content: Text('Apakah Anda yakin memilih ${votingResults[selectedNumber!]['title']}?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Tutup dialog konfirmasi
              },
              child: Text('Tidak'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Tutup dialog konfirmasi
                final selectedId = votingResults[selectedNumber!]['id'];

                // Kirim ID kandidat terpilih ke server
                final response = await http.post(
                  Uri.parse('http://localhost/get_voting_results.php'),
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode({'id': selectedId}),
                );

                if (response.statusCode == 200) {
                  final responseData = jsonDecode(response.body);
                  if (responseData['status'] == 'success') {
                    // Tampilkan dialog sukses
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text('Berhasil'),
                          content: Text('Suara Anda telah dihitung untuk kandidat terpilih.'),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: Text('OK'),
                            ),
                          ],
                        );
                      },
                    );
                  } else {
                    print('Gagal mengirim suara');
                  }
                }
              },
              child: Text('Ya'),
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
        title: Text('Bilik Page'),
      ),
      body: votingResults.isNotEmpty
          ? Column(
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: List.generate(
                    votingResults.length,
                    (index) => _buildVotingCard(index),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _onSend,
                  child: Text('Kirim'),
                ),
              ],
            )
          : Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildVotingCard(int index) {
    final result = votingResults[index];
    return GestureDetector(
      onTap: () => _onCardTap(index),
      child: Card(
        elevation: selectedNumber == index ? 5 : 1,
        margin: EdgeInsets.all(10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Container(
          width: 120,
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            image: DecorationImage(
              image: NetworkImage('http://localhost/${result['images_url']}'),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                color: Colors.black54,
                padding: EdgeInsets.all(4),
                child: Column(
                  children: [
                    Text(
                      result['title'],
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'Suara: ${result['jumlah_suara']}',
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: 5),
                    Text(
                      result['description'] ?? 'Deskripsi tidak tersedia', // Menampilkan deskripsi paslon
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
