import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  final SupabaseClient _supabase;

  ProfileRepository(this._supabase);

  Future<Map<String, dynamic>?> getStudentProfile(String userId) async {
    try {
      final response = await _supabase
          .from('student_profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateStudentProfile({
    required String userId,
    required String phone,
    required String collegeId,
    required String department,
    required double cgpa,
    required List<String> skills,
  }) async {
    await _supabase.from('student_profiles').upsert({
      'id': userId,
      'phone': phone,
      'college_id': collegeId,
      'department': department,
      'cgpa': cgpa,
      'skills': skills,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<String> uploadResume(
    String userId,
    List<int> fileBytes,
    String fileExtension,
  ) async {
    final fileName = '$userId/resume.$fileExtension';

    await _supabase.storage
        .from('resumes')
        .uploadBinary(
          fileName,
          Uint8List.fromList(fileBytes),
          fileOptions: const FileOptions(upsert: true),
        );

    final publicUrl = _supabase.storage.from('resumes').getPublicUrl(fileName);

    // Update profile with resume URL
    await _supabase
        .from('student_profiles')
        .update({'resume_url': publicUrl})
        .eq('id', userId);

    return publicUrl;
  }
}
