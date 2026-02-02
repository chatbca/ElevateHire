import 'package:freezed_annotation/freezed_annotation.dart';

part 'analytics_models.freezed.dart';
part 'analytics_models.g.dart';

/// Real-time analytics for college dashboard
@freezed
class CollegeAnalytics with _$CollegeAnalytics {
  const factory CollegeAnalytics({
    required int totalStudents,
    required int activeStudents, // Active in last 7 days
    required int totalCourses,
    required int activeCourses, // Has enrollments
    required int totalEnrollments,
    required int completedCourses,
    required double averageCompletionRate,
    required double averageProgress,
    required int assessmentsTaken,
    required double averageAssessmentScore,
    required List<EnrollmentTrend> enrollmentTrends,
    required List<CoursePerformance> topCourses,
  }) = _CollegeAnalytics;

  factory CollegeAnalytics.fromJson(Map<String, dynamic> json) =>
      _$CollegeAnalyticsFromJson(json);
}

/// Enrollment trend data point
@freezed
class EnrollmentTrend with _$EnrollmentTrend {
  const factory EnrollmentTrend({
    required DateTime date,
    required int enrollments,
    required int completions,
  }) = _EnrollmentTrend;

  factory EnrollmentTrend.fromJson(Map<String, dynamic> json) =>
      _$EnrollmentTrendFromJson(json);
}

/// Course performance metrics
@freezed
class CoursePerformance with _$CoursePerformance {
  const factory CoursePerformance({
    required String courseId,
    required String courseTitle,
    required int totalEnrollments,
    required int completions,
    required double completionRate,
    required double averageProgress,
    required double averageScore,
    required int atRiskStudents, // < 50% progress or no activity in 7 days
  }) = _CoursePerformance;

  factory CoursePerformance.fromJson(Map<String, dynamic> json) =>
      _$CoursePerformanceFromJson(json);
}

/// Student performance in a specific course
@freezed
class StudentCoursePerformance with _$StudentCoursePerformance {
  const factory StudentCoursePerformance({
    required String studentId,
    required String studentName,
    required String? studentEmail,
    required double progressPercent,
    required DateTime enrolledAt,
    required DateTime? lastAccessedAt,
    required int assessmentsTaken,
    required double? averageScore,
    required bool isAtRisk,
    required String status, // 'not_started', 'in_progress', 'completed'
  }) = _StudentCoursePerformance;

  factory StudentCoursePerformance.fromJson(Map<String, dynamic> json) =>
      _$StudentCoursePerformanceFromJson(json);
}

/// Content effectiveness metrics
@freezed
class ContentEffectiveness with _$ContentEffectiveness {
  const factory ContentEffectiveness({
    required String lectureId,
    required String lectureTitle,
    required String sectionTitle,
    required int totalViews,
    required double averageCompletionRate,
    required double averageTimeSpent, // in minutes
    required int dropOffCount, // Students who didn't complete
    required double engagementScore, // 0-100
  }) = _ContentEffectiveness;

  factory ContentEffectiveness.fromJson(Map<String, dynamic> json) =>
      _$ContentEffectivenessFromJson(json);
}
