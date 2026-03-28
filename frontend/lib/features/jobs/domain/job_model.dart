import 'package:freezed_annotation/freezed_annotation.dart';

part 'job_model.freezed.dart';
part 'job_model.g.dart';

@freezed
class Job with _$Job {
  const Job._();

  const factory Job({
    required String id,
    @JsonKey(name: 'recruiter_id') required String recruiterId,
    @JsonKey(name: 'organization_id') String? organizationId,
    required String title,
    required String description,
    String? requirements,
    String? location,
    @JsonKey(name: 'salary_range') String? salaryRange,
    @JsonKey(name: 'job_type') String? jobType,
    @JsonKey(name: 'is_featured') @Default(false) bool isFeatured,
    @Default('open') String status,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'screening_questions') List<String>? screeningQuestions,
    Map<String, dynamic>? organization, // For joined data
  }) = _Job;

  factory Job.fromJson(Map<String, dynamic> json) => _$JobFromJson(json);
}
