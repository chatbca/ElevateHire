import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/college/presentation/dashboard/college_dashboard_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/student_registration_screen.dart';
import 'features/student/presentation/student_profile_setup_screen.dart';
import 'features/student/presentation/student_dashboard_screen.dart';
import 'features/student/presentation/student_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Supabase with your project credentials
    await Supabase.initialize(
      url: 'https://cpjyqgsuqsihryxcwazv.supabase.co', // Your Supabase URL
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNwanlxZ3N1cXNpaHJ5eGN3YXp2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ2NTIyMTUsImV4cCI6MjA4MDIyODIxNX0.mGiKMA33vOSQU2O7NQRpO5UIXQSuOTWJ-7sQ22BKMw4', // Your anon key
    );
  } catch (e) {
    // Supabase initialization error - app will handle gracefully
  }
  
  runApp(const ProviderScope(child: ElevateHireApp()));
}

class ElevateHireApp extends StatelessWidget {
  const ElevateHireApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ElevateHire - College Dashboard',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthWrapper(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const AppWrapper(),
        '/student-register': (context) => const StudentRegistrationScreen(),
        '/student-profile-setup': (context) => const StudentProfileSetupScreen(),
        '/student-dashboard': (context) => const StudentDashboardScreen(),
        '/student-profile': (context) => const StudentProfileScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final session = Supabase.instance.client.auth.currentSession;
        if (session != null) {
          return const AppWrapper();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}

class AppWrapper extends StatelessWidget {
  const AppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>?>(
          future: _getUserProfile(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError || snapshot.data == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading profile',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Error: ${snapshot.error}',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Restart the app
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const AppWrapper(),
                          ),
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final profile = snapshot.data!;
            final role = profile['role'];

            // Route based on user role
            switch (role) {
              case 'student':
                return const StudentDashboardScreen();
              case 'college':
              case 'admin':
                return const CollegeDashboardScreen();
              default:
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.warning_rounded,
                        size: 64,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Unknown user role: $role',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          await Supabase.instance.client.auth.signOut();
                          if (context.mounted) {
                            Navigator.pushNamedAndRemoveUntil(
                              context, 
                              '/login', 
                              (route) => false
                            );
                          }
                        },
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );
            }
          },
        ),
      ),
    );
  }

  Future<Map<String, dynamic>?> _getUserProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return null;

    try {
      final response = await Supabase.instance.client
          .from('profiles')
          .select('*')
          .eq('id', user.id)
          .single();
      
      return response;
    } catch (e) {
      throw Exception('Failed to load user profile: $e');
    }
  }
}