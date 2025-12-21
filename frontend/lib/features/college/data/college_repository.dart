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
    // First, get students with their profiles
    var query = _supabase.from('student_profiles').select('''
      *,
      profiles!inner(full_name, email, role),
      college_departments(name, org_id),
      college_batches(name)
    ''');

    // Apply filters
    if (placementStatus != null && placementStatus != 'All') {
      query = query.eq('placement_status', placementStatus);
    }

    var results = await query;

    // Apply additional filters on client side for now
    if (collegeId != null) {
      results = results.where((student) {
        final deptOrgId = student['college_departments']?['org_id'];
        return deptOrgId == collegeId;
      }).toList();
    }

    if (department != null && department != 'All') {
      results = results.where((student) {
        final deptName = student['college_departments']?['name'];
        return deptName == department;
      }).toList();
    }

    if (batch != null && batch != 'All') {
      results = results.where((student) {
        final batchName = student['college_batches']?['name'];
        return batchName == batch;
      }).toList();
    }

    // Apply search filter
    if (searchQuery != null && searchQuery.isNotEmpty) {
      results = results.where((student) {
        final name = student['profiles']?['full_name']?.toString().toLowerCase() ?? '';
        final email = student['profiles']?['email']?.toString().toLowerCase() ?? '';
        final usn = student['usn']?.toString().toLowerCase() ?? '';
        final query = searchQuery.toLowerCase();
        
        return name.contains(query) || email.contains(query) || usn.contains(query);
      }).toList();
    }

    return results;
  }

  Future<Map<String, dynamic>> getStudentStats(String collegeId) async {
    // Get all student profiles first
    final students = await _supabase
        .from('student_profiles')
        .select('placement_status, cgpa, profiles!inner(profile_completion)');

    // Filter by college on client side for now
    final collegeStudents = students.where((student) {
      // You might need to adjust this based on how you link students to colleges
      return true; // For now, return all students
    }).toList();

    final totalStudents = collegeStudents.length;
    final placedStudents = collegeStudents.where((s) => s['placement_status'] == 'placed').length;
    
    final averageCgpa = totalStudents > 0
        ? collegeStudents
            .where((s) => s['cgpa'] != null)
            .map((s) => (s['cgpa'] as num).toDouble())
            .fold(0.0, (a, b) => a + b) / totalStudents
        : 0.0;
    
    final averageCompletion = totalStudents > 0
        ? collegeStudents
            .where((s) => s['profiles']?['profile_completion'] != null)
            .map((s) => s['profiles']['profile_completion'] as int)
            .fold(0, (a, b) => a + b) / totalStudents
        : 0;

    return {
      'total_students': totalStudents,
      'active_students': collegeStudents.where((s) => s['placement_status'] != 'not_interested').length,
      'placement_rate': totalStudents > 0 ? (placedStudents / totalStudents * 100).round() : 0,
      'average_cgpa': averageCgpa,
      'average_completion': averageCompletion,
    };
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