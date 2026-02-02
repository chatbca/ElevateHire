// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_round.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$JobRoundImpl _$$JobRoundImplFromJson(Map<String, dynamic> json) =>
    _$JobRoundImpl(
      id: json['id'] as String,
      jobId: json['job_id'] as String,
      roundNumber: (json['round_number'] as num).toInt(),
      roundType: json['round_type'] as String,
      title: json['title'] as String,
      instructions: json['instructions'] as String?,
      submissionType: json['submission_type'] as String?,
      deadlineDays: (json['deadline_days'] as num?)?.toInt() ?? 7,
      evaluationCriteria: json['evaluation_criteria'] as Map<String, dynamic>?,
      isActive: json['is_active'] as bool? ?? false,
      isMandatory: json['is_mandatory'] as bool? ?? true,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$JobRoundImplToJson(_$JobRoundImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'job_id': instance.jobId,
      'round_number': instance.roundNumber,
      'round_type': instance.roundType,
      'title': instance.title,
      'instructions': instance.instructions,
      'submission_type': instance.submissionType,
      'deadline_days': instance.deadlineDays,
      'evaluation_criteria': instance.evaluationCriteria,
      'is_active': instance.isActive,
      'is_mandatory': instance.isMandatory,
      'created_at': instance.createdAt?.toIso8601String(),
    };
