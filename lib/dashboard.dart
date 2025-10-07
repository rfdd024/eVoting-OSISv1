import 'package:flutter/material.dart';
import 'calon.dart'; // Assuming you have this page for navigation

class Dashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard'),
        backgroundColor: Colors.blue[900],
      ),
      body: Row(
        children: [
          // Sidebar with navigation drawer
          NavigationDrawer(),
          // Main content area
          Expanded(
            child: Center(
              child: Text(
                'Welcome to the Dashboard!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NavigationDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Colors.blue[900], // Dark blue sidebar color
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 50),
          // Logo in the sidebar
          Center(
            child: Image.asset(
              'assets/logo.png', // Ensure the image path is correct in your assets folder
              width: 100,
              height: 100,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.image, size: 80, color: Colors.white); // Placeholder if image fails to load
              },
            ),
          ),
          SizedBox(height: 20),
          // Home option
          ListTile(
            leading: Icon(Icons.home, color: Colors.white),
            title: Text('Home', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => Dashboard()),
              );
            },
          ),
          // Dropdown menu for additional options
          ExpansionTile(
            leading: Icon(Icons.menu, color: Colors.white),
            title: Text('Menu', style: TextStyle(color: Colors.white)),
            children: [
              ListTile(
                leading: Icon(Icons.person, color: Colors.white),
                title: Text('Pemilih', style: TextStyle(color: Colors.white)),
                onTap: () {
                  // Add navigation to 'Pemilih' page
                },
              ),
              ListTile(
                leading: Icon(Icons.people, color: Colors.white),
                title: Text('Calon', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Calon()), // Navigate to Calon page
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.account_circle, color: Colors.white),
                title: Text('Profil', style: TextStyle(color: Colors.white)),
                onTap: () {
                  // Add navigation to 'Profil' page
                },
              ),
            ],
          ),
          // Settings option
          ListTile(
            leading: Icon(Icons.settings, color: Colors.white),
            title: Text('Settings', style: TextStyle(color: Colors.white)),
            onTap: () {
              // Add navigation to 'Settings' page
            },
          ),
          // Logout option
          ListTile(
            leading: Icon(Icons.logout, color: Colors.white),
            title: Text('Logout', style: TextStyle(color: Colors.white)),
            onTap: () {
              // Implement logout and navigate back to the login page
              Navigator.popUntil(context, ModalRoute.withName('/login'));
            },
          ),
        ],
      ),
    );
  }
}
