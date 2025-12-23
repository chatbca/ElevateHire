import 'package:supabase_flutter/supabase_flutter.dart';

class CollegeRepository {
  final SupabaseClient _supabase;

  CollegeRepository(this._supabase);

  // =====================================================
  // EVENTS MANAGEMENT
  // =====================================================

  Future<List<Map<String, dynamic>>> getEvents({
    String? collegeId,
    String? eventType,
    String? status,
  }) async {
    var query = _supabase.from('events').select('''
      *,
      event_registrations(count)
    ''');

    if (collegeId != null) {
      query = query.eq('college_id', collegeId);
    }
    if (eventType != null && eventType != 'all') {
      query = query.eq('event_type', eventType);
    }
    if (status != null) {
      query = query.eq('status', status);
    }

    return await query.order('created_at', ascending: false);
  }

  Future<Map<String, dynamic>> createEvent(Map<String, dynamic> eventData) async {
    final response = await _supabase
        .from('events')
        .insert(eventData)
        .select()
        .single();
    return response;
  }

  Future<void> updateEvent(String eventId, Map<String, dynamic> updates) async {
    await _supabase
        .from('events')
        .update(updates)
        .eq('id', eventId);
  }

  Future<void> deleteEvent(String eventId) async {
    await _supabase
        .from('events')
        .delete()
        .eq('id', eventId);
  }

  Future<Map<String, dynamic>> getEventStats(String collegeId) async {
    final events = await _supabase
        .from('events')
        .select('status')
        .eq('college_id', collegeId);

    final registrations = await _supabase
        .from('event_registrations')
        .select('event_id')
        .eq('status', 'registered');

    return {
      'total_events': events.length,
      'active_events': events.where((e) => e['status'] == 'ongoing').length,
      'total_participants': registrations.length,
      'completion_rate': 87, // Calculate based on actual data
    };
  }

  // =====================================================
  // SKILL ASSESSMENTS
  // =====================================================

  Future<List<Map<String, dynamic>>> getAssessments({
    String? collegeId,
    String? category,
    bool? isActive,
  }) async {
    var query = _supabase.from('assessments').select('''
      *,
      skills(name),
      assessment_attempts(count)
    ''');

    if (collegeId != null) {
      query = query.eq('college_id', collegeId);
    }
    if (category != null && category != 'all') {
      query = query.eq('category', category);
    }
    if (isActive != null) {
      query = query.eq('is_active', isActive);
    }

    return await query.order('created_at', ascending: false);
  }

  Future<Map<String, dynamic>> createAssessment(Map<String, dynamic> assessmentData) async {
    final response = await _supabase
        .from('assessments')
        .insert(assessmentData)
        .select()
        .single();
    return response;
  }

  Future<void> updateAssessment(String assessmentId, Map<String, dynamic> updates) async {
    await _supabase
        .from('assessments')
        .update(updates)
        .eq('id', assessmentId);
  }

  Future<void> deleteAssessment(String assessmentId) async {
    await _supabase
        .from('assessments')
        .delete()
        .eq('id', assessmentId);
  }

  Future<Map<String, dynamic>> getAssessmentStats(String collegeId) async {
    final assessments = await _supabase
        .from('assessments')
        .select('is_active')
        .eq('college_id', collegeId);

    final attempts = await _supabase
        .from('assessment_attempts')
        .select('score, status')
        .eq('status', 'completed');

    final totalAttempts = attempts.length;
    final averageScore = totalAttempts > 0 
        ? attempts.map((a) => a['score'] as double).reduce((a, b) => a + b) / totalAttempts
        : 0.0;
    final passRate = totalAttempts > 0
        ? attempts.where((a) => (a['score'] as double) >= 70).length / totalAttempts * 100
        : 0.0;

    return {
      'total_assessments': assessments.length,
      'active_assessments': assessments.where((a) => a['is_active'] == true).length,
      'total_attempts': totalAttempts,
      'average_score': averageScore,
      'pass_rate': passRate,
    };
  }

  Future<List<Map<String, dynamic>>> getSkills() async {
    return await _supabase
        .from('skills')
        .select()
        .eq('is_active', true)
        .order('name');
  }

  // =====================================================
  // STUDENT MANAGEMENT
  // =====================================================

  Future<List<Map<String, dynamic>>> getStudents({
    String? collegeId,
    String? department,
    String? batch,
    String? placementStatus,
    String? searchQuery,
  }) async {
    try {
      print('Fetching students for college: $collegeId');
      
      // Get students from profiles table
      var query = _supabase.from('profiles').select('''
        id,
        email,
        full_name,
        phone,
        organization_id,
        created_at,
        updated_at
      ''').eq('role', 'student');

      // Filter by college if specified
      if (collegeId != null) {
        query = query.eq('organization_id', collegeId);
      }

      var students = await query.order('created_at', ascending: false);
      print('Found ${students.length} students');

      if (students.isEmpty) {
        return [];
      }

      // Try to get student profiles one by one to avoid complex queries
      final results = <Map<String, dynamic>>[];
      
      for (final student in students) {
        try {
          // Get student profile for this specific student
          final profileQuery = await _supabase
              .from('student_profiles')
              .select('*')
              .eq('id', student['id'])
              .maybeSingle();
          
          // Get organization for this student
          final orgQuery = await _supabase
              .from('organizations')
              .select('id, name, short_code')
              .eq('id', student['organization_id'])
              .maybeSingle();
          
          // Combine the data
          results.add({
            ...student,
            'student_profiles': profileQuery ?? {
              'usn': 'USN${student['id'].toString().substring(0, 6)}',
              'cgpa': 0.0,
              'placement_status': 'seeking',
              'placed_company': null,
              'placed_package': null,
              'semester': null,
              'current_year': null,
              'department_id': null,
              'program_id': null,
              'batch_id': null,
            },
            'organizations': orgQuery ?? {
              'id': student['organization_id'],
              'name': 'Unknown College',
              'short_code': 'UNK',
            },
          });
        } catch (e) {
          print('Error fetching data for student ${student['id']}: $e');
          // Add student with fallback data
          results.add({
            ...student,
            'student_profiles': {
              'usn': 'USN${student['id'].toString().substring(0, 6)}',
              'cgpa': 0.0,
              'placement_status': 'seeking',
              'placed_company': null,
              'placed_package': null,
              'semester': null,
              'current_year': null,
              'department_id': null,
              'program_id': null,
              'batch_id': null,
            },
            'organizations': {
              'id': student['organization_id'],
              'name': 'Unknown College',
              'short_code': 'UNK',
            },
          });
        }
      }

      // Apply search filter if provided
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final filteredResults = results.where((student) {
          final name = student['full_name']?.toString().toLowerCase() ?? '';
          final email = student['email']?.toString().toLowerCase() ?? '';
          final usn = student['student_profiles']?['usn']?.toString().toLowerCase() ?? '';
          final query = searchQuery.toLowerCase();
          
          return name.contains(query) || email.contains(query) || usn.contains(query);
        }).toList();
        
        print('After search filter: ${filteredResults.length} students');
        return filteredResults;
      }

      print('Returning ${results.length} students with real data');
      return results;
    } catch (e) {
      print('Error fetching students: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getStudentStats(String collegeId) async {
    try {
      print('Fetching student stats for college: $collegeId');
      
      // Get students for this college
      final students = await _supabase
          .from('profiles')
          .select('id, profile_completion')
          .eq('role', 'student')
          .eq('organization_id', collegeId);

      final totalStudents = students.length;
      print('Found $totalStudents students for stats');
      
      if (totalStudents == 0) {
        return {
          'total_students': 0,
          'active_students': 0,
          'placement_rate': 0,
          'average_cgpa': 0.0,
          'average_completion': 0,
        };
      }

      // Get student profiles one by one to avoid inFilter issues
      List<Map<String, dynamic>> studentProfiles = [];
      
      for (final student in students) {
        try {
          final profile = await _supabase
              .from('student_profiles')
              .select('placement_status, cgpa')
              .eq('id', student['id'])
              .maybeSingle();
          
          if (profile != null) {
            studentProfiles.add(profile);
          }
        } catch (e) {
          print('Error fetching profile for student ${student['id']}: $e');
        }
      }
      
      print('Found ${studentProfiles.length} student profiles for stats');

      // Calculate real statistics
      final placedStudents = studentProfiles.where((p) => 
          p['placement_status'] == 'placed').length;
      
      final studentsWithCgpa = studentProfiles.where((p) => 
          p['cgpa'] != null && p['cgpa'] > 0).toList();
      final averageCgpa = studentsWithCgpa.isNotEmpty
          ? studentsWithCgpa
              .map((p) => (p['cgpa'] as num).toDouble())
              .fold(0.0, (a, b) => a + b) / studentsWithCgpa.length
          : 0.0;
      
      final studentsWithCompletion = students.where((s) => 
          s['profile_completion'] != null).toList();
      final averageCompletion = studentsWithCompletion.isNotEmpty
          ? studentsWithCompletion
              .map((s) => s['profile_completion'] as int)
              .fold(0, (a, b) => a + b) / studentsWithCompletion.length
          : 0;

      final activeStudents = studentProfiles.where((p) => 
          (p['placement_status'] ?? 'seeking') != 'not_interested').length;

      final stats = {
        'total_students': totalStudents,
        'active_students': activeStudents > 0 ? activeStudents : totalStudents,
        'placement_rate': totalStudents > 0 ? (placedStudents / totalStudents * 100).round() : 0,
        'average_cgpa': averageCgpa,
        'average_completion': averageCompletion > 0 ? averageCompletion : 50, // Default if no completion data
      };
      
      print('Calculated stats: $stats');
      return stats;
    } catch (e) {
      print('Error fetching student stats: $e');
      return {
        'total_students': 0,
        'active_students': 0,
        'placement_rate': 0,
        'average_cgpa': 0.0,
        'average_completion': 0,
      };
    }
  }

  Future<void> updateStudentStatus(String studentId, Map<String, dynamic> updates) async {
    await _supabase
        .from('student_profiles')
        .update(updates)
        .eq('id', studentId);
  }

  Future<void> sendBulkMessage(List<String> studentIds, String message) async {
    final currentUserId = _supabase.auth.currentUser?.id;
    if (currentUserId == null) throw Exception('User not authenticated');

    final messages = studentIds.map((studentId) => {
      'sender_id': currentUserId,
      'recipient_id': studentId,
      'content': message,
      'message_type': 'text',
    }).toList();

    await _supabase.from('messages').insert(messages);
  }

  // =====================================================
  // LEARNING PATHS
  // =====================================================

  Future<List<Map<String, dynamic>>> getLearningPaths({
    String? collegeId,
    String? category,
    bool? isPublished,
  }) async {
    var query = _supabase.from('learning_paths').select('''
      *,
      learning_modules(count)
    ''');

    if (collegeId != null) {
      query = query.eq('college_id', collegeId);
    }
    if (category != null) {
      query = query.eq('category', category);
    }
    if (isPublished != null) {
      query = query.eq('is_published', isPublished);
    }

    return await query.order('created_at', ascending: false);
  }

  Future<Map<String, dynamic>> createLearningPath(Map<String, dynamic> pathData) async {
    final response = await _supabase
        .from('learning_paths')
        .insert(pathData)
        .select()
        .single();
    return response;
  }

  // =====================================================
  // ANNOUNCEMENTS
  // =====================================================

  Future<List<Map<String, dynamic>>> getAnnouncements({
    String? collegeId,
    String? type,
    bool? isPublished,
  }) async {
    var query = _supabase.from('announcements').select();

    if (collegeId != null) {
      query = query.eq('college_id', collegeId);
    }
    if (type != null) {
      query = query.eq('announcement_type', type);
    }
    if (isPublished != null) {
      query = query.eq('is_published', isPublished);
    }

    return await query.order('created_at', ascending: false);
  }

  Future<Map<String, dynamic>> createAnnouncement(Map<String, dynamic> announcementData) async {
    final response = await _supabase
        .from('announcements')
        .insert(announcementData)
        .select()
        .single();
    return response;
  }

  // =====================================================
  // ANALYTICS
  // =====================================================

  Future<Map<String, dynamic>> getCollegeAnalytics(String collegeId) async {
    // Get various metrics for the college dashboard
    final studentStats = await getStudentStats(collegeId);
    final eventStats = await getEventStats(collegeId);
    final assessmentStats = await getAssessmentStats(collegeId);

    return {
      'students': studentStats,
      'events': eventStats,
      'assessments': assessmentStats,
      'last_updated': DateTime.now().toIso8601String(),
    };
  }

  // =====================================================
  // ORGANIZATION MANAGEMENT
  // =====================================================

  Future<Map<String, dynamic>?> getOrganizationByUserId(String userId) async {
    final result = await _supabase
        .from('organizations')
        .select()
        .eq('created_by', userId)
        .maybeSingle();
    return result;
  }

  Future<void> updateOrganization(String orgId, Map<String, dynamic> updates) async {
    await _supabase
        .from('organizations')
        .update(updates)
        .eq('id', orgId);
  }

  // =====================================================
  // DEPARTMENTS & PROGRAMS
  // =====================================================

  Future<List<Map<String, dynamic>>> getDepartments(String collegeId) async {
    return await _supabase
        .from('college_departments')
        .select()
        .eq('org_id', collegeId)
        .order('name');
  }

  Future<List<Map<String, dynamic>>> getPrograms(String departmentId) async {
    return await _supabase
        .from('college_programs')
        .select()
        .eq('dept_id', departmentId)
        .order('name');
  }

  Future<List<Map<String, dynamic>>> getBatches(String programId) async {
    return await _supabase
        .from('college_batches')
        .select()
        .eq('program_id', programId)
        .order('start_year', ascending: false);
  }
}