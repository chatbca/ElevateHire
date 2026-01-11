// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CollegeAnalyticsImpl _$$CollegeAnalyticsImplFromJson(
  Map<String, dynamic> json,
) => _$CollegeAnalyticsImpl(
  totalStudents: (json['totalStudents'] as num).toInt(),
  activeStudents: (json['activeStudents'] as num).toInt(),
  totalCourses: (json['totalCourses'] as num).toInt(),
  activeCourses: (json['activeCourses'] as num).toInt(),
  totalEnrollments: (json['totalEnrollments'] as num).toInt(),
  completedCourses: (json['completedCourses'] as num).toInt(),
  averageCompletionRate: (json['averageCompletionRate'] as num).toDouble(),
  averageProgress: (json['averageProgress'] as num).toDouble(),
  assessmentsTaken: (json['assessmentsTaken'] as num).toInt(),
  averageAssessmentScore: (json['averageAssessmentScore'] as num).toDouble(),
  enrollmentTrends: (json['enrollmentTrends'] as List<dynamic>)
      .map((e) => EnrollmentTrend.fromJson(e as Map<String, dynamic>))
      .toList(),
  topCourses: (json['topCourses'] as List<dynamic>)
      .map((e) => CoursePerformance.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$CollegeAnalyticsImplToJson(
  _$CollegeAnalyticsImpl instance,
) => <String, dynamic>{
  'totalStudents': instance.totalStudents,
  'activeStudents': instance.activeStudents,
  'totalCourses': instance.totalCourses,
  'activeCourses': instance.activeCourses,
  'totalEnrollments': instance.totalEnrollments,
  'completedCourses': instance.completedCourses,
  'averageCompletionRate': instance.averageCompletionRate,
  'averageProgress': instance.averageProgress,
  'assessmentsTaken': instance.assessmentsTaken,
  'averageAssessmentScore': instance.averageAssessmentScore,
  'enrollmentTrends': instance.enrollmentTrends,
  'topCourses': instance.topCourses,
};

_$EnrollmentTrendImpl _$$EnrollmentTrendImplFromJson(
  Map<String, dynamic> json,
) => _$EnrollmentTrendImpl(
  date: DateTime.parse(json['date'] as String),
  enrollments: (json['enrollments'] as num).toInt(),
  completions: (json['completions'] as num).toInt(),
);

Map<String, dynamic> _$$EnrollmentTrendImplToJson(
  _$EnrollmentTrendImpl instance,
) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'enrollments': instance.enrollments,
  'completions': instance.completions,
};

_$CoursePerformanceImpl _$$CoursePerformanceImplFromJson(
  Map<String, dynamic> json,
) => _$CoursePerformanceImpl(
  courseId: json['courseId'] as String,
  courseTitle: json['courseTitle'] as String,
  totalEnrollments: (json['totalEnrollments'] as num).toInt(),
  completions: (json['completions'] as num).toInt(),
  completionRate: (json['completionRate'] as num).toDouble(),
  averageProgress: (json['averageProgress'] as num).toDouble(),
  averageScore: (json['averageScore'] as num).toDouble(),
  atRiskStudents: (json['atRiskStudents'] as num).toInt(),
);

Map<String, dynamic> _$$CoursePerformanceImplToJson(
  _$CoursePerformanceImpl instance,
) => <String, dynamic>{
  'courseId': instance.courseId,
  'courseTitle': instance.courseTitle,
  'totalEnrollments': instance.totalEnrollments,
  'completions': instance.completions,
  'completionRate': instance.completionRate,
  'averageProgress': instance.averageProgress,
  'averageScore': instance.averageScore,
  'atRiskStudents': instance.atRiskStudents,
};

_$StudentCoursePerformanceImpl _$$StudentCoursePerformanceImplFromJson(
  Map<String, dynamic> json,
) => _$StudentCoursePerformanceImpl(
  studentId: json['studentId'] as String,
  studentName: json['studentName'] as String,
  studentEmail: json['studentEmail'] as String?,
  progressPercent: (json['progressPercent'] as num).toDouble(),
  enrolledAt: DateTime.parse(json['enrolledAt'] as String),
  lastAccessedAt: json['lastAccessedAt'] == null
      ? null
      : DateTime.parse(json['lastAccessedAt'] as String),
  assessmentsTaken: (json['assessmentsTaken'] as num).toInt(),
  averageScore: (json['averageScore'] as num?)?.toDouble(),
  isAtRisk: json['isAtRisk'] as bool,
  status: json['status'] as String,
);

Map<String, dynamic> _$$StudentCoursePerformanceImplToJson(
  _$StudentCoursePerformanceImpl instance,
) => <String, dynamic>{
  'studentId': instance.studentId,
  'studentName': instance.studentName,
  'studentEmail': instance.studentEmail,
  'progressPercent': instance.progressPercent,
  'enrolledAt': instance.enrolledAt.toIso8601String(),
  'lastAccessedAt': instance.lastAccessedAt?.toIso8601String(),
  'assessmentsTaken': instance.assessmentsTaken,
  'averageScore': instance.averageScore,
  'isAtRisk': instance.isAtRisk,
  'status': instance.status,
};

_$ContentEffectivenessImpl _$$ContentEffectivenessImplFromJson(
  Map<String, dynamic> json,
) => _$ContentEffectivenessImpl(
  lectureId: json['lectureId'] as String,
  lectureTitle: json['lectureTitle'] as String,
  sectionTitle: json['sectionTitle'] as String,
  totalViews: (json['totalViews'] as num).toInt(),
  averageCompletionRate: (json['averageCompletionRate'] as num).toDouble(),
  averageTimeSpent: (json['averageTimeSpent'] as num).toDouble(),
  dropOffCount: (json['dropOffCount'] as num).toInt(),
  engagementScore: (json['engagementScore'] as num).toDouble(),
);

Map<String, dynamic> _$$ContentEffectivenessImplToJson(
  _$ContentEffectivenessImpl instance,
) => <String, dynamic>{
  'lectureId': instance.lectureId,
  'lectureTitle': instance.lectureTitle,
  'sectionTitle': instance.sectionTitle,
  'totalViews': instance.totalViews,
  'averageCompletionRate': instance.averageCompletionRate,
  'averageTimeSpent': instance.averageTimeSpent,
  'dropOffCount': instance.dropOffCount,
  'engagementScore': instance.engagementScore,
};
