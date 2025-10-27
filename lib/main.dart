// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/home/dashboard_screen.dart';
import 'screens/workout/workout_planner_screen.dart';
import 'screens/progress/progress_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';
import 'services/error_handler.dart';
import 'services/notification_service.dart';
import 'screens/profile/settings_screen.dart';
import 'screens/progress/weight_tracking_screen.dart';
import 'screens/workout/workout_templates_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    ErrorHandler.logError('FlutterError', details.exception, details.stack);
  };

  try {
    await Firebase.initializeApp();
    await NotificationService().initialize();
    runApp(PantheonFitApp());
  } catch (e, stackTrace) {
    ErrorHandler.logError('Firebase Initialization', e, stackTrace);
    runApp(PantheonFitApp(initializationError: true));
  }
}

class PantheonFitApp extends StatefulWidget {
  final bool initializationError;

  const PantheonFitApp({Key? key, this.initializationError = false}) : super(key: key);

  @override
  State<PantheonFitApp> createState() => _PantheonFitAppState();
}

class _PantheonFitAppState extends State<PantheonFitApp> {
  @override
  Widget build(BuildContext context) {
    if (widget.initializationError) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text(
                  'Failed to initialize app',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text('Please check your internet connection'),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {},
                  child: Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'PantheonFit',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            debugShowCheckedModeBanner: false,
            home: AuthenticationWrapper(),
            routes: {
              '/login': (context) => LoginScreen(),
              '/register': (context) => RegisterScreen(),
              '/onboarding': (context) => OnboardingScreen(),
              '/dashboard': (context) => DashboardScreen(),
              '/home': (context) => DashboardScreen(),
              '/workout': (context) => WorkoutPlannerScreen(),
              '/progress': (context) => ProgressScreen(),
              '/profile': (context) => ProfileScreen(),
              '/settings': (context) => SettingsScreen(),
              '/weight-tracking': (context) => WeightTrackingScreen(),
              '/workout-templates': (context) => WorkoutTemplatesScreen(),
            },
          );
        },
      ),
    );
  }
}

class AuthenticationWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading...'),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(snapshot.data!.uid)
                .get(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (userSnapshot.hasError) {
                return Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.red),
                        SizedBox(height: 16),
                        Text('Error loading user data'),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () async {
                            await FirebaseAuth.instance.signOut();
                          },
                          child: Text('Back to Login'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                final userData = userSnapshot.data!.data() as Map<String, dynamic>?;
                final onboardingComplete = userData?['onboardingCompleted'] ?? false;

                if (onboardingComplete) {
                  _setupUserNotifications();
                  return DashboardScreen();
                } else {
                  return OnboardingScreen();
                }
              } else {
                return OnboardingScreen();
              }
            },
          );
        }

        return LoginScreen();
      },
    );
  }

  Future<void> _setupUserNotifications() async {
    try {
      final hasPermission = await NotificationService().requestPermissions();
      
      if (hasPermission) {
        await NotificationService().updateScheduledNotifications();
      }
    } catch (e) {
      print('Error setting up notifications: $e');
    }
  }
}