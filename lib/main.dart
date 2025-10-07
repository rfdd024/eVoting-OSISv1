import 'package:flutter/material.dart';
import 'login_admin.dart';
import 'register_user.dart';
import 'login_user.dart'; // Import file login_user.dart

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  // Mendefinisikan warna primer konstan untuk digunakan kembali
  static const Color primaryColor = Color(0xFF003366);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Voting',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSwatch().copyWith(primary: primaryColor),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryColor,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        scaffoldBackgroundColor: Colors.white,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      home: const HomePage(),
      routes: {
        '/login_admin': (context) => LoginAdminPage(),
        '/register_user': (context) => RegisterUserPage(),
        '/login_user': (context) => LoginUserPage(),
        // Tambahkan rute tambahan di sini jika diperlukan
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);
  
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Metode untuk menyegarkan HomePage dan menampilkan notifikasi SnackBar
  void _refreshHome() {
    setState(() {
      // Memicu rebuild untuk menyegarkan UI
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Halaman Home berhasil direfresh!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green[600],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onMenuSelected(String choice) {
    switch (choice) {
      case 'Home':
        _refreshHome();
        break;
      case 'Login Admin':
        Navigator.pushNamed(context, '/login_admin');
        break;
      case 'Register Pemilih':
        Navigator.pushNamed(context, '/register_user');
        break;
      default:
        // Opsional: menangani pilihan yang tidak dikenal
        break;
    }
  }

  void _onPemilihanButtonPressed() {
    Navigator.pushNamed(context, '/login_user');
  }

  @override
  Widget build(BuildContext context) {
    // Mendapatkan ukuran layar dan orientasi untuk responsivitas
    final size = MediaQuery.of(context).size;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    // Mendefinisikan ukuran dinamis berdasarkan orientasi
    final double logoSize = isPortrait ? size.width * 0.3 : size.height * 0.3;
    final double bodyFontSize = isPortrait ? size.width * 0.025 : size.height * 0.025;
    final double eVotingFontSize = isPortrait ? size.width * 0.04 : size.height * 0.04;
    final double appBarTitleFontSize = isPortrait ? size.width * 0.035 : size.height * 0.035;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Image.asset(
              'images/logoSMK1.jpg',
              fit: BoxFit.cover,
              width: 40,
              height: 40,
            ),
          ),
        ),
        title: FittedBox(
          child: Text(
            'SMK Negeri 01 Kota Bengkulu',
            style: TextStyle(
              color: Colors.white,
              fontSize: appBarTitleFontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu, color: Colors.white),
            onSelected: _onMenuSelected,
            itemBuilder: (BuildContext context) {
              const List<String> choices = [
                'Home',
                'Login Admin',
                'Register Pemilih',
              ];
              return choices.map((String choice) {
                return PopupMenuItem<String>(
                  value: choice,
                  child: Row(
                    children: [
                      Icon(_getIconForChoice(choice), color: Colors.black),
                      const SizedBox(width: 10),
                      Text(choice),
                    ],
                  ),
                );
              }).toList();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Image.asset(
                  'images/logo.png',
                  width: logoSize,
                  height: logoSize,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 5),
                Text(
                  'E-Voting OSIS',
                  style: TextStyle(
                    fontSize: eVotingFontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _onPemilihanButtonPressed,
                  child: Text(
                    'Pilih Paslon',
                    style: TextStyle(
                      fontSize: bodyFontSize,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(color: Colors.black54, thickness: 2),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              '© Rafid PPLG 2024',
              style: TextStyle(
                color: Colors.black,
                fontSize: bodyFontSize * 0.8,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForChoice(String choice) {
    switch (choice) {
      case 'Home':
        return Icons.home;
      case 'Login Admin':
        return Icons.admin_panel_settings;
      case 'Register Pemilih':
        return Icons.how_to_vote;
      default:
        return Icons.help;
    }
  }
}
