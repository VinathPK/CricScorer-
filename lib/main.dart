import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'screens/home_screen.dart';
import 'screens/auth_screen.dart';
import 'app_state.dart';
import 'auth_service.dart';
import 'firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CricketApp());
}

class CricketApp extends StatelessWidget {
  const CricketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cricket Scorer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const AuthGate(),
    );
  }
}

/// Listens to Firebase Auth state and shows either the auth screen or
/// the home screen. On first login, triggers data migration.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _initializing = false;
  String? _lastUid;

  Future<void> _initForUser(String uid) async {
    try {
      // Set the user ID in FirebaseService so all queries are scoped
      FirebaseService().setUserId(uid);

      // Migrate top-level data for the first user to login
      await FirebaseService().migrateTopLevelData();

      // Reset and reload app state for this user
      AppState().reset();
      await AppState().init();
    } catch (e) {
      debugPrint('Error initializing user data: $e');
    } finally {
      if (mounted) setState(() => _initializing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        // Waiting for auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen('Checking authentication...');
        }

        final user = snapshot.data;

        // Not logged in → show auth screen
        if (user == null) {
          _lastUid = null;
          return const AuthScreen();
        }

        // Logged in → initialize data, then show home
        if (_lastUid != user.uid) {
          _lastUid = user.uid;
          _initializing = true;
          // Defer async init to after the current build frame
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _initForUser(user.uid);
          });
          return _buildLoadingScreen('Loading your data...');
        }

        if (_initializing) {
          return _buildLoadingScreen('Loading your data...');
        }

        return const HomeScreen();
      },
    );
  }

  Widget _buildLoadingScreen(String message) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('lib/assets/background.webp'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                color: Color(0xFF8B0000),
                strokeWidth: 3,
              ),
              const SizedBox(height: 20),
              Text(
                message,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}