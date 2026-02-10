import 'package:freezed_annotation/freezed_annotation.dart';

part 'analytics_models.freezed.dart';
part 'analytics_models.g.dart';

/// Real-time analytics for college dashboard
@freezed
class CollegeAnalytics with _$CollegeAnalytics {
  const factory CollegeAnalytics({
    required int totalStudents,
    required int activeStudents, // Active in last 7 days
    required int connectedCompanies,
    required int pendingCompanyRequests,
    required int studentsSelected,
    required int mockInterviewsTaken,
    required int studentsInMock,
    required List<EnrollmentTrend> enrollmentTrends,
    required List<DeptPlacementStats> departmentStats,
    required List<CompanyPlacementInfo> topCompanies,
    required List<StudentPlacementInfo> recentPlacements,
    @Default(0) int activeAssignments,
    @Default(0) int totalCollegeCourses,
    @Default([]) List<EngagementMetric> engagementMetrics,
  }) = _CollegeAnalytics;

  factory CollegeAnalytics.fromJson(Map<String, dynamic> json) =>
      _$CollegeAnalyticsFromJson(json);
}

/// Categorical engagement metrics (e.g., Tests, Assignments, Mocks)
@freezed
class EngagementMetric with _$EngagementMetric {
  const factory EngagementMetric({
    required String label,
    required int value,
    required double
    percentage, // 0.0 to 1.0 (relative to total students or max)
  }) = _EngagementMetric;

  factory EngagementMetric.fromJson(Map<String, dynamic> json) =>
      _$EngagementMetricFromJson(json);
}

/// Placement stats by department
@freezed
class DeptPlacementStats with _$DeptPlacementStats {
  const factory DeptPlacementStats({
    required String department,
    required int totalStudents,
    required int placedStudents,
    required double placementRate,
  }) = _DeptPlacementStats;

  factory DeptPlacementStats.fromJson(Map<String, dynamic> json) =>
      _$DeptPlacementStatsFromJson(json);
}

/// Company-wise recruitment information
@freezed
class CompanyPlacementInfo with _$CompanyPlacementInfo {
  const factory CompanyPlacementInfo({
    required String companyName,
    required String? logoUrl,
    required int applications,
    required int selections,
    required double selectionRate,
    required double? averagePackage,
  }) = _CompanyPlacementInfo;

  factory CompanyPlacementInfo.fromJson(Map<String, dynamic> json) =>
      _$CompanyPlacementInfoFromJson(json);
}

/// Student-wise placement details
@freezed
class StudentPlacementInfo with _$StudentPlacementInfo {
  const factory StudentPlacementInfo({
    required String studentId,
    required String studentName,
    required String? department,
    required String? batch,
    required String status, // placed, seeking, not_interested
    required int mockAttempts,
    required String? placedCompany,
    required double? packageAmount,
  }) = _StudentPlacementInfo;

  factory StudentPlacementInfo.fromJson(Map<String, dynamic> json) =>
      _$StudentPlacementInfoFromJson(json);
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

/// Course performance metrics (Retained for detailed views if needed)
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
    required int atRiskStudents,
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
