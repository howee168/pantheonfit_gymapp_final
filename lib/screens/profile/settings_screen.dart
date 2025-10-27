// lib/screens/profile/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../../theme/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _workoutReminders = true;
  bool _restDayReminders = false;
  bool _achievementNotifications = true;
  String _theme = 'system'; // light, dark, system
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      setState(() {
        _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
        _workoutReminders = prefs.getBool('workout_reminders') ?? true;
        _restDayReminders = prefs.getBool('rest_day_reminders') ?? false;
        _achievementNotifications = prefs.getBool('achievement_notifications') ?? true;
        _theme = prefs.getString('theme') ?? 'system';
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading settings: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_enabled', _notificationsEnabled);
      await prefs.setBool('workout_reminders', _workoutReminders);
      await prefs.setBool('rest_day_reminders', _restDayReminders);
      await prefs.setBool('achievement_notifications', _achievementNotifications);
      // Remove this line: await prefs.setString('theme', _theme);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Settings saved successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving settings: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('Settings')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveSettings,
            tooltip: 'Save Settings',
          ),
        ],
      ),
      body: ListView(
        children: [
          _buildSectionHeader('Appearance'),
          _buildRadioTile(
            'Light Theme',
            _theme == 'light',
            Icons.light_mode,
                () {
              setState(() => _theme = 'light');
              Provider.of<ThemeProvider>(context, listen: false).setThemeMode('light');
            },
          ),
          _buildRadioTile(
            'Dark Theme',
            _theme == 'dark',
            Icons.dark_mode,
                () {
              setState(() => _theme = 'dark');
              Provider.of<ThemeProvider>(context, listen: false).setThemeMode('dark');
            },
          ),
          _buildRadioTile(
            'System Default',
            _theme == 'system',
            Icons.settings_brightness,
                () {
              setState(() => _theme = 'system');
              Provider.of<ThemeProvider>(context, listen: false).setThemeMode('system');
            },
          ),
          Divider(),

          _buildSectionHeader('Account'),
          _buildActionTile(
            'Change Password',
            Icons.lock,
            _changePassword,
          ),
          _buildActionTile(
            'Export Data',
            Icons.download,
            _exportData,
          ),
          _buildActionTile(
            'Delete Account',
            Icons.delete_forever,
            _deleteAccount,
            color: Colors.red,
          ),
          Divider(),

          _buildSectionHeader('About'),
          _buildInfoTile('Version', '1.0.0', Icons.info),
          _buildActionTile(
            'Privacy Policy',
            Icons.privacy_tip,
                () {
              // Navigate to privacy policy
            },
          ),
          _buildActionTile(
            'Terms of Service',
            Icons.description,
                () {
              // Navigate to terms
            },
          ),

          SizedBox(height: 32),
          Padding(
            padding: EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _saveSettings,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text('Save Settings', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
      String title,
      bool value,
      IconData icon,
      Function(bool) onChanged, {
        bool enabled = true,
      }) {
    return ListTile(
      leading: Icon(icon, color: enabled ? Theme.of(context).primaryColor : Colors.grey),
      title: Text(
        title,
        style: TextStyle(color: enabled ? Colors.black : Colors.grey),
      ),
      trailing: Switch(
        value: value,
        onChanged: enabled ? onChanged : null,
        activeColor: Theme.of(context).primaryColor,
      ),
    );
  }

  Widget _buildRadioTile(
      String title,
      bool selected,
      IconData icon,
      VoidCallback onTap,
      ) {
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? Theme.of(context).primaryColor : Colors.grey,
      ),
      title: Text(title),
      trailing: Radio(
        value: selected,
        groupValue: true,
        onChanged: (value) => onTap(),
        activeColor: Theme.of(context).primaryColor,
      ),
      onTap: onTap,
    );
  }

  Widget _buildActionTile(String title, IconData icon, VoidCallback onTap, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? Theme.of(context).primaryColor),
      title: Text(title, style: TextStyle(color: color)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile(String title, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title),
      trailing: Text(value, style: TextStyle(color: Colors.grey[600])),
    );
  }

  Future<void> _changePassword() async {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Password'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Current Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'New Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Confirm New Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (newPasswordController.text != confirmPasswordController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Passwords do not match')),
                );
                return;
              }

              if (newPasswordController.text.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Password must be at least 6 characters')),
                );
                return;
              }

              try {
                User? user = FirebaseAuth.instance.currentUser;
                if (user != null && user.email != null) {
                  // Re-authenticate
                  AuthCredential credential = EmailAuthProvider.credential(
                    email: user.email!,
                    password: currentPasswordController.text,
                  );
                  await user.reauthenticateWithCredential(credential);

                  // Update password
                  await user.updatePassword(newPasswordController.text);

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Password changed successfully!')),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: Text('Change'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Export Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.fitness_center),
              title: Text('Export Workouts'),
              trailing: Icon(Icons.download),
              onTap: () async {
                Navigator.pop(context);
                await _exportWorkouts();
              },
            ),
            ListTile(
              leading: Icon(Icons.trending_up),
              title: Text('Export Progress'),
              trailing: Icon(Icons.download),
              onTap: () async {
                Navigator.pop(context);
                await _exportProgress();
              },
            ),
            ListTile(
              leading: Icon(Icons.folder_zip),
              title: Text('Export All Data'),
              trailing: Icon(Icons.download),
              onTap: () async {
                Navigator.pop(context);
                await _exportAllData();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportWorkouts() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        QuerySnapshot snapshot = await FirebaseFirestore.instance
            .collection('workouts')
            .where('userId', isEqualTo: user.uid)
            .get();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported ${snapshot.docs.length} workouts (feature in progress)')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error exporting: $e')),
      );
    }
  }

  Future<void> _exportProgress() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Progress export feature coming soon!')),
    );
  }

  Future<void> _exportAllData() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Full data export feature coming soon!')),
    );
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning, color: Colors.red, size: 48),
            SizedBox(height: 16),
            Text(
              'This action cannot be undone!',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('All your data will be permanently deleted.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        User? user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          // Delete user data from Firestore
          await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();

          // Delete workouts
          QuerySnapshot workouts = await FirebaseFirestore.instance
              .collection('workouts')
              .where('userId', isEqualTo: user.uid)
              .get();

          for (var doc in workouts.docs) {
            await doc.reference.delete();
          }

          // Delete user account
          await user.delete();

          Navigator.pushReplacementNamed(context, '/login');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Account deleted successfully')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting account: $e')),
        );
      }
    }
  }
}