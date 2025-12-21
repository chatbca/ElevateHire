import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _supabase;

  AuthRepository(this._supabase);

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  User? get currentUser => _supabase.auth.currentUser;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String role,
    required Map<String, dynamic> additionalData,
  }) async {
    Map<String, dynamic> metadata = {'role': role, ...additionalData};

    // Auto-Link Logic for Students & Faculty
    if (role == 'student' || role == 'faculty') {
      try {
        final emailDomain = email.split('@').last.toLowerCase();
        final org = await _supabase
            .from('organizations')
            .select('id')
            .eq('allowed_emails_domain', emailDomain)
            .maybeSingle();

        if (org != null) {
          metadata['organization_id'] = org['id'];
        }
      } catch (_) {
        // Continue without linking if check fails
      }
    }

    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: metadata,
    );

    // For students, create additional profile data after successful signup
    if (response.user != null && role == 'student') {
      try {
        // Update the profile with student-specific data
        await _supabase.from('profiles').update({
          'full_name': additionalData['full_name'],
          'phone': additionalData['phone'],
          'organization_id': additionalData['college_id'],
          'department_id': additionalData['department_id'],
          'program_id': additionalData['program_id'],
          'batch_id': additionalData['batch_id'],
          'usn': additionalData['usn'],
          'current_semester': additionalData['current_semester'],
          'cgpa': additionalData['cgpa'],
          'profile_completion': 30, // Basic info completed
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', response.user!.id);

        // Notify college about new student registration
        if (additionalData['college_id'] != null) {
          try {
            await _supabase.functions.invoke('notify-college-student-registration', body: {
              'studentId': response.user!.id,
              'collegeId': additionalData['college_id'],
              'studentName': additionalData['full_name'],
              'studentEmail': email,
            });
            print('College notification sent successfully');
          } catch (e) {
            print('Error sending college notification: $e');
            // Don't fail registration if notification fails
          }
        }
      } catch (e) {
        print('Error updating student profile: $e');
      }
    }

    return response;
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return response;
  }
}
