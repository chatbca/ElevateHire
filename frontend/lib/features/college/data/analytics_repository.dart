import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/analytics_models.dart';

class CollegeAnalyticsRepository {
  final SupabaseClient _client;

  CollegeAnalyticsRepository(this._client);

  /// Get overall college analytics
  Future<CollegeAnalytics> getCollegeAnalytics(String organizationId) async {
    print('AnalyticsRepo: Fetching for org $organizationId');
    try {
      // Get basic stats
      final countResp = await _client.rpc(
        'get_dashboard_student_count',
        params: {'org_id': organizationId},
      );
      final totalStudents = countResp as int;
      print('AnalyticsRepo: Total students: $totalStudents');

      // Active students
      int activeStudents = 0;
      try {
        final activeStudentsResp = await _client.rpc(
          'get_active_students_count',
          params: {'org_id': organizationId, 'days': 7},
        );
        activeStudents = activeStudentsResp as int? ?? 0;
        print('AnalyticsRepo: Active students: $activeStudents');
      } catch (e) {
        print('AnalyticsRepo: Error fetching active students: $e');
      }

      // Course stats
      final coursesResp = await _client
          .from('learning_courses')
          .select('id, provider_id')
          .eq('provider_id', organizationId);

      final courses = coursesResp as List;
      final totalCourses = courses.length;
      print('AnalyticsRepo: Total courses: $totalCourses');

      // Enrollments
      Map<String, dynamic> stats = {};
      try {
        final enrollmentsResp = await _client.rpc(
          'get_course_enrollment_stats',
          params: {'org_id': organizationId},
        );
        stats = enrollmentsResp as Map<String, dynamic>? ?? {};
        print('AnalyticsRepo: Enrollment stats fetched: $stats');
      } catch (e) {
        print('AnalyticsRepo: Error fetching enrollment stats: $e');
      }

      // Enrollment trends
      List<EnrollmentTrend> trends = [];
      try {
        final trendsResp = await _client.rpc(
          'get_enrollment_trends',
          params: {'org_id': organizationId, 'days': 30},
        );
        trends =
            (trendsResp as List?)
                ?.map(
                  (t) => EnrollmentTrend.fromJson(t as Map<String, dynamic>),
                )
                .toList() ??
            [];
        print('AnalyticsRepo: Trends fetched: ${trends.length}');
      } catch (e) {
        print('AnalyticsRepo: Error fetching trends: $e');
      }

      // Top courses
      List<CoursePerformance> topCourses = [];
      try {
        final topCoursesResp = await _client.rpc(
          'get_top_courses',
          params: {'org_id': organizationId, 'limit_count': 10},
        );
        topCourses =
            (topCoursesResp as List?)
                ?.map(
                  (c) => CoursePerformance.fromJson(c as Map<String, dynamic>),
                )
                .toList() ??
            [];
        print('AnalyticsRepo: Top courses fetched: ${topCourses.length}');
      } catch (e) {
        print('AnalyticsRepo: Error fetching top courses: $e');
      }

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
        averageAssessmentScore: (stats['avg_assessment_score'] ?? 0.0)
            .toDouble(),
        enrollmentTrends: trends,
        topCourses: topCourses,
      );
    } catch (e, stack) {
      print('AnalyticsRepo: CRITICAL ERROR: $e\n$stack');
      rethrow;
    }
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
