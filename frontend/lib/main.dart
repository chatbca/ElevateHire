import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/college/presentation/dashboard/college_dashboard_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/role_selection_screen.dart';
import 'features/auth/presentation/student_registration_screen.dart';
import 'features/auth/presentation/college_registration_screen.dart';
import 'features/auth/presentation/recruiter_registration_screen.dart';
import 'features/auth/presentation/email_verification_screen.dart';
import 'features/student/presentation/student_profile_setup_screen.dart';
import 'features/student/presentation/student_dashboard_screen.dart';
import 'features/student/presentation/student_profile_screen.dart';
import 'features/interview/presentation/interview_landing_screen.dart';
import 'features/interview/presentation/learning_hub_screen.dart';
import 'features/interview/presentation/question_bank_screen.dart';
import 'features/interview/presentation/interview_result_screen.dart';
import 'features/interview/domain/interview_models.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    print("Warning: .env file not found, using defaults. Error: $e");
  }

  try {
    // Initialize Supabase with your project credentials
    await Supabase.initialize(
      url: 'https://cpjyqgsuqsihryxcwazv.supabase.co', // Your Supabase URL
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNwanlxZ3N1cXNpaHJ5eGN3YXp2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ2NTIyMTUsImV4cCI6MjA4MDIyODIxNX0.mGiKMA33vOSQU2O7NQRpO5UIXQSuOTWJ-7sQ22BKMw4', // Your anon key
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
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthWrapper(),
        '/login': (context) => const LoginScreen(),
        '/role-selection': (context) => const RoleSelectionScreen(),
        '/student-register': (context) => const StudentRegistrationScreen(),
        '/college-register': (context) => const CollegeRegistrationScreen(),
        '/recruiter-register': (context) => const RecruiterRegistrationScreen(),
        '/email-verification': (context) => const EmailVerificationScreen(),
        '/dashboard': (context) => const AppWrapper(),
        '/student-profile-setup': (context) =>
            const StudentProfileSetupScreen(),
        '/student-dashboard': (context) => const StudentDashboardScreen(),
        '/student-profile': (context) => const StudentProfileScreen(),
        '/interview-prep': (context) => const InterviewLandingScreen(),
        '/interview-learning': (context) => const LearningHubScreen(),
        '/interview-question': (context) => const QuestionBankScreen(),
        '/interview-result': (context) {
          final attempt =
              ModalRoute.of(context)!.settings.arguments as InterviewAttempt;
          return InterviewResultScreen(attempt: attempt);
        },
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
        final user = Supabase.instance.client.auth.currentUser;

        if (session != null && user != null) {
          // Check if email is verified
          if (user.emailConfirmedAt == null) {
            return const EmailVerificationScreen();
          }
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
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
                        const SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: () async {
                            // Force logout and go to login
                            await Supabase.instance.client.auth.signOut();
                            if (context.mounted) {
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                '/login',
                                (route) => false,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                          ),
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }

            final profile = snapshot.data!;
            final role = profile['role'];
            final profileCompletion = profile['profile_completion'] ?? 0;
            final isProfileComplete = profile['is_profile_complete'] ?? false;

            // Check if profile needs to be completed
            if (role == 'student' &&
                (!isProfileComplete || profileCompletion < 100)) {
              return const StudentProfileSetupScreen();
            }

            // Route based on user role
            switch (role) {
              case 'student':
                return const StudentDashboardScreen();
              case 'college':
              case 'college_admin':
              case 'admin':
                return const CollegeDashboardScreen();
              case 'recruiter':
              case 'HR':
                // For now, redirect recruiters to a placeholder or college dashboard
                // You can create a RecruiterDashboardScreen later
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.business_center_rounded,
                        size: 64,
                        color: Colors.orange,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Recruiter Dashboard',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Coming Soon!',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                );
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
                              (route) => false,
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
      // If profile doesn't exist, create a basic one
      if (e.toString().contains('No rows found')) {
        try {
          // Create a basic profile for the user
          await Supabase.instance.client.from('profiles').insert({
            'id': user.id,
            'email': user.email,
            'role': user.userMetadata?['role'] ?? 'student',
            'full_name': user.userMetadata?['full_name'] ?? 'User',
            'profile_completion': 10,
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          });

          // Try to fetch the profile again
          final response = await Supabase.instance.client
              .from('profiles')
              .select('*')
              .eq('id', user.id)
              .single();

          return response;
        } catch (createError) {
          throw Exception('Failed to create user profile: $createError');
        }
      }
      throw Exception('Failed to load user profile: $e');
    }
  }
}
