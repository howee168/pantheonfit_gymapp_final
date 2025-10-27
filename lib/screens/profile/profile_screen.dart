// lib/screens/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';
import '../../widgets/bottom_nav_bar.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'notification_settings_screen.dart';


class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _currentIndex = 3;
  UserModel? _userModel;
  bool _isLoading = true;

  void _openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditProfileScreen()),
    );

    // If user updated profile, reload data
    if (result == true) {
      _loadUserData();
    }
  }

  void _openNotificationSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NotificationSettingsScreen()),
    );
  }


  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();

        if (doc.exists) {
          setState(() {
            _userModel = UserModel.fromFirestore(doc);
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error loading user data: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
   /* if (_isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }*/

    if (_userModel == null) {
      return Scaffold(
        body: Center(child: Text("No user data found")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),  // ← Tapping this opens Settings
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProfileHeader(),
            SizedBox(height: 24),
            _buildStatsRow(),
            SizedBox(height: 24),
            _buildMenuSection(),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          _navigateToScreen(index);
        },
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
            child: Icon(Icons.person,
                size: 50, color: Theme.of(context).primaryColor),
          ),
          SizedBox(height: 16),
          Text(_userModel!.name,
              style: Theme.of(context).textTheme.headlineMedium),
          Text(_userModel!.email,
              style: Theme.of(context).textTheme.bodyMedium),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildProfileStat('Height', '${_userModel!.height} cm'),
              _buildProfileStat('Weight', '${_userModel!.weight} kg'),
              _buildProfileStat('Age', '${_userModel!.age} yrs'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStat(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label,
            style: TextStyle(color: Colors.grey[600], fontSize: 14)),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.fitness_center,
                    color: Theme.of(context).primaryColor, size: 32),
                SizedBox(height: 8),
                Text('${_userModel!.totalWorkouts}',
                    style:
                    TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Text('Total Workouts',
                    style:
                    TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(Icons.trending_up, color: Colors.green, size: 32),
                SizedBox(height: 8),
                Text('${_userModel!.workoutStreak}',
                    style:
                    TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Text('Day Streak',
                    style:
                    TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuSection() {
    final menuItems = [
      {'title': 'Edit Profile', 'icon': Icons.edit, 'onTap': _openEditProfile},
      {'title': 'Workout History', 'icon': Icons.history, 'onTap': () {}},
      {'title': 'Notification Settings', 'icon': Icons.notifications, 'onTap': _openNotificationSettings},
      {'title': 'Privacy & Security', 'icon': Icons.security, 'onTap': () {}},
      {'title': 'Help & Support', 'icon': Icons.help, 'onTap': () {}},
      {'title': 'About', 'icon': Icons.info, 'onTap': () {}},
      {'title': 'Sign Out', 'icon': Icons.logout, 'onTap': _signOut},
    ];

    return Column(
      children: menuItems.map((item) {
        return Container(
          margin: EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: Icon(item['icon'] as IconData,
                color: Theme.of(context).primaryColor),
            title: Text(item['title'] as String),
            trailing:
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: item['onTap'] as VoidCallback,
          ),
        );
      }).toList(),
    );
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.palette),
              title: Text('Theme'),
              trailing: Switch(value: true, onChanged: (value) {}),
            ),
            ListTile(
              leading: Icon(Icons.language),
              title: Text('Language'),
              trailing: Text('English'),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.notifications),
              title: Text('Push Notifications'),
              trailing: Switch(value: true, onChanged: (value) {}),
            ),
          ],
        ),
      ),
    );
  }

  void _signOut() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _navigateToScreen(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/dashboard');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/workout');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/progress');
        break;
      case 3:
        break; // already here
    }
  }
}
