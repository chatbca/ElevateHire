import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/analytics_models.dart';

class CollegeAnalyticsRepository {
  final SupabaseClient _client;

  CollegeAnalyticsRepository(this._client);

  /// Get overall college analytics
  Future<CollegeAnalytics> getCollegeAnalytics(String organizationId) async {
    // Get basic stats
    final studentsResp = await _client
        .from('profiles')
        .select('id')
        .eq('organization_id', organizationId)
        .eq('role', 'student');

    final totalStudents = (studentsResp as List).length;

    // Active students (accessed platform in last 7 days)
    final activeStudentsResp = await _client.rpc(
      'get_active_students_count',
      params: {'org_id': organizationId, 'days': 7},
    );

    final activeStudents = activeStudentsResp as int;

    // Course stats
    final coursesResp = await _client
        .from('learning_courses')
        .select('id, provider_id')
        .eq('provider_id', organizationId);

    final courses = coursesResp as List;
    final totalCourses = courses.length;

    // Enrollments
    final enrollmentsResp = await _client.rpc(
      'get_course_enrollment_stats',
      params: {'org_id': organizationId},
    );

    final stats = enrollmentsResp as Map<String, dynamic>;

    // Enrollment trends (last 30 days)
    final trendsResp = await _client.rpc(
      'get_enrollment_trends',
      params: {'org_id': organizationId, 'days': 30},
    );

    final trends = (trendsResp as List)
        .map((t) => EnrollmentTrend.fromJson(t as Map<String, dynamic>))
        .toList();

    // Top courses
    final topCoursesResp = await _client.rpc(
      'get_top_courses',
      params: {'org_id': organizationId, 'limit_count': 10},
    );

    final topCourses = (topCoursesResp as List)
        .map((c) => CoursePerformance.fromJson(c as Map<String, dynamic>))
        .toList();

    return CollegeAnalytics(
      totalStudents: totalStudents,
      activeStudents: activeStudents,
      totalCourses: totalCourses,
      activeCourses: stats['active_courses'] ?? 0,
      totalEnrollments: stats['total_enrollments'] ?? 0,
      completedCourses: stats['completed_courses'] ?? 0,
      averageCompletionRate: (stats['avg_completion_rate'] ?? 0.0).toDouble(),
      averageProgress: (stats['avg_progress'] ?? 0.0).toDouble(),
      assessmentsTaken: stats['assessments_taken'] ?? 0,
      averageAssessmentScore: (stats['avg_assessment_score'] ?? 0.0).toDouble(),
      enrollmentTrends: trends,
      topCourses: topCourses,
    );
  }

  /// Get detailed analytics for a specific course
  Future<List<StudentCoursePerformance>> getCourseStudentPerformance(
    String courseId,
  ) async {
    final resp = await _client.rpc(
      'get_course_student_performance',
      params: {'course_id_param': courseId},
    );

    return (resp as List)
        .map(
          (s) => StudentCoursePerformance.fromJson(s as Map<String, dynamic>),
        )
        .toList();
  }

  /// Get content effectiveness for a course
  Future<List<ContentEffectiveness>> getContentEffectiveness(
    String courseId,
  ) async {
    final resp = await _client.rpc(
      'get_content_effectiveness',
      params: {'course_id_param': courseId},
    );

    return (resp as List)
        .map((c) => ContentEffectiveness.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  /// Get at-risk students across all courses
  Future<List<StudentCoursePerformance>> getAtRiskStudents(
    String organizationId,
  ) async {
    final resp = await _client.rpc(
      'get_at_risk_students',
      params: {'org_id': organizationId},
    );

    return (resp as List)
        .map(
          (s) => StudentCoursePerformance.fromJson(s as Map<String, dynamic>),
        )
        .toList();
  }
}
