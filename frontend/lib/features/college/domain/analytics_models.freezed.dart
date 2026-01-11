// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'analytics_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

CollegeAnalytics _$CollegeAnalyticsFromJson(Map<String, dynamic> json) {
  return _CollegeAnalytics.fromJson(json);
}

/// @nodoc
mixin _$CollegeAnalytics {
  int get totalStudents => throw _privateConstructorUsedError;
  int get activeStudents =>
      throw _privateConstructorUsedError; // Active in last 7 days
  int get totalCourses => throw _privateConstructorUsedError;
  int get activeCourses =>
      throw _privateConstructorUsedError; // Has enrollments
  int get totalEnrollments => throw _privateConstructorUsedError;
  int get completedCourses => throw _privateConstructorUsedError;
  double get averageCompletionRate => throw _privateConstructorUsedError;
  double get averageProgress => throw _privateConstructorUsedError;
  int get assessmentsTaken => throw _privateConstructorUsedError;
  double get averageAssessmentScore => throw _privateConstructorUsedError;
  List<EnrollmentTrend> get enrollmentTrends =>
      throw _privateConstructorUsedError;
  List<CoursePerformance> get topCourses => throw _privateConstructorUsedError;

  /// Serializes this CollegeAnalytics to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CollegeAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CollegeAnalyticsCopyWith<CollegeAnalytics> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CollegeAnalyticsCopyWith<$Res> {
  factory $CollegeAnalyticsCopyWith(
    CollegeAnalytics value,
    $Res Function(CollegeAnalytics) then,
  ) = _$CollegeAnalyticsCopyWithImpl<$Res, CollegeAnalytics>;
  @useResult
  $Res call({
    int totalStudents,
    int activeStudents,
    int totalCourses,
    int activeCourses,
    int totalEnrollments,
    int completedCourses,
    double averageCompletionRate,
    double averageProgress,
    int assessmentsTaken,
    double averageAssessmentScore,
    List<EnrollmentTrend> enrollmentTrends,
    List<CoursePerformance> topCourses,
  });
}

/// @nodoc
class _$CollegeAnalyticsCopyWithImpl<$Res, $Val extends CollegeAnalytics>
    implements $CollegeAnalyticsCopyWith<$Res> {
  _$CollegeAnalyticsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CollegeAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalStudents = null,
    Object? activeStudents = null,
    Object? totalCourses = null,
    Object? activeCourses = null,
    Object? totalEnrollments = null,
    Object? completedCourses = null,
    Object? averageCompletionRate = null,
    Object? averageProgress = null,
    Object? assessmentsTaken = null,
    Object? averageAssessmentScore = null,
    Object? enrollmentTrends = null,
    Object? topCourses = null,
  }) {
    return _then(
      _value.copyWith(
            totalStudents: null == totalStudents
                ? _value.totalStudents
                : totalStudents // ignore: cast_nullable_to_non_nullable
                      as int,
            activeStudents: null == activeStudents
                ? _value.activeStudents
                : activeStudents // ignore: cast_nullable_to_non_nullable
                      as int,
            totalCourses: null == totalCourses
                ? _value.totalCourses
                : totalCourses // ignore: cast_nullable_to_non_nullable
                      as int,
            activeCourses: null == activeCourses
                ? _value.activeCourses
                : activeCourses // ignore: cast_nullable_to_non_nullable
                      as int,
            totalEnrollments: null == totalEnrollments
                ? _value.totalEnrollments
                : totalEnrollments // ignore: cast_nullable_to_non_nullable
                      as int,
            completedCourses: null == completedCourses
                ? _value.completedCourses
                : completedCourses // ignore: cast_nullable_to_non_nullable
                      as int,
            averageCompletionRate: null == averageCompletionRate
                ? _value.averageCompletionRate
                : averageCompletionRate // ignore: cast_nullable_to_non_nullable
                      as double,
            averageProgress: null == averageProgress
                ? _value.averageProgress
                : averageProgress // ignore: cast_nullable_to_non_nullable
                      as double,
            assessmentsTaken: null == assessmentsTaken
                ? _value.assessmentsTaken
                : assessmentsTaken // ignore: cast_nullable_to_non_nullable
                      as int,
            averageAssessmentScore: null == averageAssessmentScore
                ? _value.averageAssessmentScore
                : averageAssessmentScore // ignore: cast_nullable_to_non_nullable
                      as double,
            enrollmentTrends: null == enrollmentTrends
                ? _value.enrollmentTrends
                : enrollmentTrends // ignore: cast_nullable_to_non_nullable
                      as List<EnrollmentTrend>,
            topCourses: null == topCourses
                ? _value.topCourses
                : topCourses // ignore: cast_nullable_to_non_nullable
                      as List<CoursePerformance>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CollegeAnalyticsImplCopyWith<$Res>
    implements $CollegeAnalyticsCopyWith<$Res> {
  factory _$$CollegeAnalyticsImplCopyWith(
    _$CollegeAnalyticsImpl value,
    $Res Function(_$CollegeAnalyticsImpl) then,
  ) = __$$CollegeAnalyticsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int totalStudents,
    int activeStudents,
    int totalCourses,
    int activeCourses,
    int totalEnrollments,
    int completedCourses,
    double averageCompletionRate,
    double averageProgress,
    int assessmentsTaken,
    double averageAssessmentScore,
    List<EnrollmentTrend> enrollmentTrends,
    List<CoursePerformance> topCourses,
  });
}

/// @nodoc
class __$$CollegeAnalyticsImplCopyWithImpl<$Res>
    extends _$CollegeAnalyticsCopyWithImpl<$Res, _$CollegeAnalyticsImpl>
    implements _$$CollegeAnalyticsImplCopyWith<$Res> {
  __$$CollegeAnalyticsImplCopyWithImpl(
    _$CollegeAnalyticsImpl _value,
    $Res Function(_$CollegeAnalyticsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CollegeAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalStudents = null,
    Object? activeStudents = null,
    Object? totalCourses = null,
    Object? activeCourses = null,
    Object? totalEnrollments = null,
    Object? completedCourses = null,
    Object? averageCompletionRate = null,
    Object? averageProgress = null,
    Object? assessmentsTaken = null,
    Object? averageAssessmentScore = null,
    Object? enrollmentTrends = null,
    Object? topCourses = null,
  }) {
    return _then(
      _$CollegeAnalyticsImpl(
        totalStudents: null == totalStudents
            ? _value.totalStudents
            : totalStudents // ignore: cast_nullable_to_non_nullable
                  as int,
        activeStudents: null == activeStudents
            ? _value.activeStudents
            : activeStudents // ignore: cast_nullable_to_non_nullable
                  as int,
        totalCourses: null == totalCourses
            ? _value.totalCourses
            : totalCourses // ignore: cast_nullable_to_non_nullable
                  as int,
        activeCourses: null == activeCourses
            ? _value.activeCourses
            : activeCourses // ignore: cast_nullable_to_non_nullable
                  as int,
        totalEnrollments: null == totalEnrollments
            ? _value.totalEnrollments
            : totalEnrollments // ignore: cast_nullable_to_non_nullable
                  as int,
        completedCourses: null == completedCourses
            ? _value.completedCourses
            : completedCourses // ignore: cast_nullable_to_non_nullable
                  as int,
        averageCompletionRate: null == averageCompletionRate
            ? _value.averageCompletionRate
            : averageCompletionRate // ignore: cast_nullable_to_non_nullable
                  as double,
        averageProgress: null == averageProgress
            ? _value.averageProgress
            : averageProgress // ignore: cast_nullable_to_non_nullable
                  as double,
        assessmentsTaken: null == assessmentsTaken
            ? _value.assessmentsTaken
            : assessmentsTaken // ignore: cast_nullable_to_non_nullable
                  as int,
        averageAssessmentScore: null == averageAssessmentScore
            ? _value.averageAssessmentScore
            : averageAssessmentScore // ignore: cast_nullable_to_non_nullable
                  as double,
        enrollmentTrends: null == enrollmentTrends
            ? _value._enrollmentTrends
            : enrollmentTrends // ignore: cast_nullable_to_non_nullable
                  as List<EnrollmentTrend>,
        topCourses: null == topCourses
            ? _value._topCourses
            : topCourses // ignore: cast_nullable_to_non_nullable
                  as List<CoursePerformance>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CollegeAnalyticsImpl implements _CollegeAnalytics {
  const _$CollegeAnalyticsImpl({
    required this.totalStudents,
    required this.activeStudents,
    required this.totalCourses,
    required this.activeCourses,
    required this.totalEnrollments,
    required this.completedCourses,
    required this.averageCompletionRate,
    required this.averageProgress,
    required this.assessmentsTaken,
    required this.averageAssessmentScore,
    required final List<EnrollmentTrend> enrollmentTrends,
    required final List<CoursePerformance> topCourses,
  }) : _enrollmentTrends = enrollmentTrends,
       _topCourses = topCourses;

  factory _$CollegeAnalyticsImpl.fromJson(Map<String, dynamic> json) =>
      _$$CollegeAnalyticsImplFromJson(json);

  @override
  final int totalStudents;
  @override
  final int activeStudents;
  // Active in last 7 days
  @override
  final int totalCourses;
  @override
  final int activeCourses;
  // Has enrollments
  @override
  final int totalEnrollments;
  @override
  final int completedCourses;
  @override
  final double averageCompletionRate;
  @override
  final double averageProgress;
  @override
  final int assessmentsTaken;
  @override
  final double averageAssessmentScore;
  final List<EnrollmentTrend> _enrollmentTrends;
  @override
  List<EnrollmentTrend> get enrollmentTrends {
    if (_enrollmentTrends is EqualUnmodifiableListView)
      return _enrollmentTrends;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_enrollmentTrends);
  }

  final List<CoursePerformance> _topCourses;
  @override
  List<CoursePerformance> get topCourses {
    if (_topCourses is EqualUnmodifiableListView) return _topCourses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_topCourses);
  }

  @override
  String toString() {
    return 'CollegeAnalytics(totalStudents: $totalStudents, activeStudents: $activeStudents, totalCourses: $totalCourses, activeCourses: $activeCourses, totalEnrollments: $totalEnrollments, completedCourses: $completedCourses, averageCompletionRate: $averageCompletionRate, averageProgress: $averageProgress, assessmentsTaken: $assessmentsTaken, averageAssessmentScore: $averageAssessmentScore, enrollmentTrends: $enrollmentTrends, topCourses: $topCourses)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CollegeAnalyticsImpl &&
            (identical(other.totalStudents, totalStudents) ||
                other.totalStudents == totalStudents) &&
            (identical(other.activeStudents, activeStudents) ||
                other.activeStudents == activeStudents) &&
            (identical(other.totalCourses, totalCourses) ||
                other.totalCourses == totalCourses) &&
            (identical(other.activeCourses, activeCourses) ||
                other.activeCourses == activeCourses) &&
            (identical(other.totalEnrollments, totalEnrollments) ||
                other.totalEnrollments == totalEnrollments) &&
            (identical(other.completedCourses, completedCourses) ||
                other.completedCourses == completedCourses) &&
            (identical(other.averageCompletionRate, averageCompletionRate) ||
                other.averageCompletionRate == averageCompletionRate) &&
            (identical(other.averageProgress, averageProgress) ||
                other.averageProgress == averageProgress) &&
            (identical(other.assessmentsTaken, assessmentsTaken) ||
                other.assessmentsTaken == assessmentsTaken) &&
            (identical(other.averageAssessmentScore, averageAssessmentScore) ||
                other.averageAssessmentScore == averageAssessmentScore) &&
            const DeepCollectionEquality().equals(
              other._enrollmentTrends,
              _enrollmentTrends,
            ) &&
            const DeepCollectionEquality().equals(
              other._topCourses,
              _topCourses,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    totalStudents,
    activeStudents,
    totalCourses,
    activeCourses,
    totalEnrollments,
    completedCourses,
    averageCompletionRate,
    averageProgress,
    assessmentsTaken,
    averageAssessmentScore,
    const DeepCollectionEquality().hash(_enrollmentTrends),
    const DeepCollectionEquality().hash(_topCourses),
  );

  /// Create a copy of CollegeAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CollegeAnalyticsImplCopyWith<_$CollegeAnalyticsImpl> get copyWith =>
      __$$CollegeAnalyticsImplCopyWithImpl<_$CollegeAnalyticsImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$CollegeAnalyticsImplToJson(this);
  }
}

abstract class _CollegeAnalytics implements CollegeAnalytics {
  const factory _CollegeAnalytics({
    required final int totalStudents,
    required final int activeStudents,
    required final int totalCourses,
    required final int activeCourses,
    required final int totalEnrollments,
    required final int completedCourses,
    required final double averageCompletionRate,
    required final double averageProgress,
    required final int assessmentsTaken,
    required final double averageAssessmentScore,
    required final List<EnrollmentTrend> enrollmentTrends,
    required final List<CoursePerformance> topCourses,
  }) = _$CollegeAnalyticsImpl;

  factory _CollegeAnalytics.fromJson(Map<String, dynamic> json) =
      _$CollegeAnalyticsImpl.fromJson;

  @override
  int get totalStudents;
  @override
  int get activeStudents; // Active in last 7 days
  @override
  int get totalCourses;
  @override
  int get activeCourses; // Has enrollments
  @override
  int get totalEnrollments;
  @override
  int get completedCourses;
  @override
  double get averageCompletionRate;
  @override
  double get averageProgress;
  @override
  int get assessmentsTaken;
  @override
  double get averageAssessmentScore;
  @override
  List<EnrollmentTrend> get enrollmentTrends;
  @override
  List<CoursePerformance> get topCourses;

  /// Create a copy of CollegeAnalytics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CollegeAnalyticsImplCopyWith<_$CollegeAnalyticsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

EnrollmentTrend _$EnrollmentTrendFromJson(Map<String, dynamic> json) {
  return _EnrollmentTrend.fromJson(json);
}

/// @nodoc
mixin _$EnrollmentTrend {
  DateTime get date => throw _privateConstructorUsedError;
  int get enrollments => throw _privateConstructorUsedError;
  int get completions => throw _privateConstructorUsedError;

  /// Serializes this EnrollmentTrend to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EnrollmentTrend
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EnrollmentTrendCopyWith<EnrollmentTrend> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EnrollmentTrendCopyWith<$Res> {
  factory $EnrollmentTrendCopyWith(
    EnrollmentTrend value,
    $Res Function(EnrollmentTrend) then,
  ) = _$EnrollmentTrendCopyWithImpl<$Res, EnrollmentTrend>;
  @useResult
  $Res call({DateTime date, int enrollments, int completions});
}

/// @nodoc
class _$EnrollmentTrendCopyWithImpl<$Res, $Val extends EnrollmentTrend>
    implements $EnrollmentTrendCopyWith<$Res> {
  _$EnrollmentTrendCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EnrollmentTrend
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? enrollments = null,
    Object? completions = null,
  }) {
    return _then(
      _value.copyWith(
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            enrollments: null == enrollments
                ? _value.enrollments
                : enrollments // ignore: cast_nullable_to_non_nullable
                      as int,
            completions: null == completions
                ? _value.completions
                : completions // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$EnrollmentTrendImplCopyWith<$Res>
    implements $EnrollmentTrendCopyWith<$Res> {
  factory _$$EnrollmentTrendImplCopyWith(
    _$EnrollmentTrendImpl value,
    $Res Function(_$EnrollmentTrendImpl) then,
  ) = __$$EnrollmentTrendImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({DateTime date, int enrollments, int completions});
}

/// @nodoc
class __$$EnrollmentTrendImplCopyWithImpl<$Res>
    extends _$EnrollmentTrendCopyWithImpl<$Res, _$EnrollmentTrendImpl>
    implements _$$EnrollmentTrendImplCopyWith<$Res> {
  __$$EnrollmentTrendImplCopyWithImpl(
    _$EnrollmentTrendImpl _value,
    $Res Function(_$EnrollmentTrendImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of EnrollmentTrend
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? enrollments = null,
    Object? completions = null,
  }) {
    return _then(
      _$EnrollmentTrendImpl(
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        enrollments: null == enrollments
            ? _value.enrollments
            : enrollments // ignore: cast_nullable_to_non_nullable
                  as int,
        completions: null == completions
            ? _value.completions
            : completions // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$EnrollmentTrendImpl implements _EnrollmentTrend {
  const _$EnrollmentTrendImpl({
    required this.date,
    required this.enrollments,
    required this.completions,
  });

  factory _$EnrollmentTrendImpl.fromJson(Map<String, dynamic> json) =>
      _$$EnrollmentTrendImplFromJson(json);

  @override
  final DateTime date;
  @override
  final int enrollments;
  @override
  final int completions;

  @override
  String toString() {
    return 'EnrollmentTrend(date: $date, enrollments: $enrollments, completions: $completions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EnrollmentTrendImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.enrollments, enrollments) ||
                other.enrollments == enrollments) &&
            (identical(other.completions, completions) ||
                other.completions == completions));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, date, enrollments, completions);

  /// Create a copy of EnrollmentTrend
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EnrollmentTrendImplCopyWith<_$EnrollmentTrendImpl> get copyWith =>
      __$$EnrollmentTrendImplCopyWithImpl<_$EnrollmentTrendImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$EnrollmentTrendImplToJson(this);
  }
}

abstract class _EnrollmentTrend implements EnrollmentTrend {
  const factory _EnrollmentTrend({
    required final DateTime date,
    required final int enrollments,
    required final int completions,
  }) = _$EnrollmentTrendImpl;

  factory _EnrollmentTrend.fromJson(Map<String, dynamic> json) =
      _$EnrollmentTrendImpl.fromJson;

  @override
  DateTime get date;
  @override
  int get enrollments;
  @override
  int get completions;

  /// Create a copy of EnrollmentTrend
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EnrollmentTrendImplCopyWith<_$EnrollmentTrendImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CoursePerformance _$CoursePerformanceFromJson(Map<String, dynamic> json) {
  return _CoursePerformance.fromJson(json);
}

/// @nodoc
mixin _$CoursePerformance {
  String get courseId => throw _privateConstructorUsedError;
  String get courseTitle => throw _privateConstructorUsedError;
  int get totalEnrollments => throw _privateConstructorUsedError;
  int get completions => throw _privateConstructorUsedError;
  double get completionRate => throw _privateConstructorUsedError;
  double get averageProgress => throw _privateConstructorUsedError;
  double get averageScore => throw _privateConstructorUsedError;
  int get atRiskStudents => throw _privateConstructorUsedError;

  /// Serializes this CoursePerformance to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CoursePerformance
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CoursePerformanceCopyWith<CoursePerformance> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CoursePerformanceCopyWith<$Res> {
  factory $CoursePerformanceCopyWith(
    CoursePerformance value,
    $Res Function(CoursePerformance) then,
  ) = _$CoursePerformanceCopyWithImpl<$Res, CoursePerformance>;
  @useResult
  $Res call({
    String courseId,
    String courseTitle,
    int totalEnrollments,
    int completions,
    double completionRate,
    double averageProgress,
    double averageScore,
    int atRiskStudents,
  });
}

/// @nodoc
class _$CoursePerformanceCopyWithImpl<$Res, $Val extends CoursePerformance>
    implements $CoursePerformanceCopyWith<$Res> {
  _$CoursePerformanceCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CoursePerformance
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? courseId = null,
    Object? courseTitle = null,
    Object? totalEnrollments = null,
    Object? completions = null,
    Object? completionRate = null,
    Object? averageProgress = null,
    Object? averageScore = null,
    Object? atRiskStudents = null,
  }) {
    return _then(
      _value.copyWith(
            courseId: null == courseId
                ? _value.courseId
                : courseId // ignore: cast_nullable_to_non_nullable
                      as String,
            courseTitle: null == courseTitle
                ? _value.courseTitle
                : courseTitle // ignore: cast_nullable_to_non_nullable
                      as String,
            totalEnrollments: null == totalEnrollments
                ? _value.totalEnrollments
                : totalEnrollments // ignore: cast_nullable_to_non_nullable
                      as int,
            completions: null == completions
                ? _value.completions
                : completions // ignore: cast_nullable_to_non_nullable
                      as int,
            completionRate: null == completionRate
                ? _value.completionRate
                : completionRate // ignore: cast_nullable_to_non_nullable
                      as double,
            averageProgress: null == averageProgress
                ? _value.averageProgress
                : averageProgress // ignore: cast_nullable_to_non_nullable
                      as double,
            averageScore: null == averageScore
                ? _value.averageScore
                : averageScore // ignore: cast_nullable_to_non_nullable
                      as double,
            atRiskStudents: null == atRiskStudents
                ? _value.atRiskStudents
                : atRiskStudents // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CoursePerformanceImplCopyWith<$Res>
    implements $CoursePerformanceCopyWith<$Res> {
  factory _$$CoursePerformanceImplCopyWith(
    _$CoursePerformanceImpl value,
    $Res Function(_$CoursePerformanceImpl) then,
  ) = __$$CoursePerformanceImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String courseId,
    String courseTitle,
    int totalEnrollments,
    int completions,
    double completionRate,
    double averageProgress,
    double averageScore,
    int atRiskStudents,
  });
}

/// @nodoc
class __$$CoursePerformanceImplCopyWithImpl<$Res>
    extends _$CoursePerformanceCopyWithImpl<$Res, _$CoursePerformanceImpl>
    implements _$$CoursePerformanceImplCopyWith<$Res> {
  __$$CoursePerformanceImplCopyWithImpl(
    _$CoursePerformanceImpl _value,
    $Res Function(_$CoursePerformanceImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CoursePerformance
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? courseId = null,
    Object? courseTitle = null,
    Object? totalEnrollments = null,
    Object? completions = null,
    Object? completionRate = null,
    Object? averageProgress = null,
    Object? averageScore = null,
    Object? atRiskStudents = null,
  }) {
    return _then(
      _$CoursePerformanceImpl(
        courseId: null == courseId
            ? _value.courseId
            : courseId // ignore: cast_nullable_to_non_nullable
                  as String,
        courseTitle: null == courseTitle
            ? _value.courseTitle
            : courseTitle // ignore: cast_nullable_to_non_nullable
                  as String,
        totalEnrollments: null == totalEnrollments
            ? _value.totalEnrollments
            : totalEnrollments // ignore: cast_nullable_to_non_nullable
                  as int,
        completions: null == completions
            ? _value.completions
            : completions // ignore: cast_nullable_to_non_nullable
                  as int,
        completionRate: null == completionRate
            ? _value.completionRate
            : completionRate // ignore: cast_nullable_to_non_nullable
                  as double,
        averageProgress: null == averageProgress
            ? _value.averageProgress
            : averageProgress // ignore: cast_nullable_to_non_nullable
                  as double,
        averageScore: null == averageScore
            ? _value.averageScore
            : averageScore // ignore: cast_nullable_to_non_nullable
                  as double,
        atRiskStudents: null == atRiskStudents
            ? _value.atRiskStudents
            : atRiskStudents // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CoursePerformanceImpl implements _CoursePerformance {
  const _$CoursePerformanceImpl({
    required this.courseId,
    required this.courseTitle,
    required this.totalEnrollments,
    required this.completions,
    required this.completionRate,
    required this.averageProgress,
    required this.averageScore,
    required this.atRiskStudents,
  });

  factory _$CoursePerformanceImpl.fromJson(Map<String, dynamic> json) =>
      _$$CoursePerformanceImplFromJson(json);

  @override
  final String courseId;
  @override
  final String courseTitle;
  @override
  final int totalEnrollments;
  @override
  final int completions;
  @override
  final double completionRate;
  @override
  final double averageProgress;
  @override
  final double averageScore;
  @override
  final int atRiskStudents;

  @override
  String toString() {
    return 'CoursePerformance(courseId: $courseId, courseTitle: $courseTitle, totalEnrollments: $totalEnrollments, completions: $completions, completionRate: $completionRate, averageProgress: $averageProgress, averageScore: $averageScore, atRiskStudents: $atRiskStudents)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CoursePerformanceImpl &&
            (identical(other.courseId, courseId) ||
                other.courseId == courseId) &&
            (identical(other.courseTitle, courseTitle) ||
                other.courseTitle == courseTitle) &&
            (identical(other.totalEnrollments, totalEnrollments) ||
                other.totalEnrollments == totalEnrollments) &&
            (identical(other.completions, completions) ||
                other.completions == completions) &&
            (identical(other.completionRate, completionRate) ||
                other.completionRate == completionRate) &&
            (identical(other.averageProgress, averageProgress) ||
                other.averageProgress == averageProgress) &&
            (identical(other.averageScore, averageScore) ||
                other.averageScore == averageScore) &&
            (identical(other.atRiskStudents, atRiskStudents) ||
                other.atRiskStudents == atRiskStudents));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    courseId,
    courseTitle,
    totalEnrollments,
    completions,
    completionRate,
    averageProgress,
    averageScore,
    atRiskStudents,
  );

  /// Create a copy of CoursePerformance
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CoursePerformanceImplCopyWith<_$CoursePerformanceImpl> get copyWith =>
      __$$CoursePerformanceImplCopyWithImpl<_$CoursePerformanceImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$CoursePerformanceImplToJson(this);
  }
}

abstract class _CoursePerformance implements CoursePerformance {
  const factory _CoursePerformance({
    required final String courseId,
    required final String courseTitle,
    required final int totalEnrollments,
    required final int completions,
    required final double completionRate,
    required final double averageProgress,
    required final double averageScore,
    required final int atRiskStudents,
  }) = _$CoursePerformanceImpl;

  factory _CoursePerformance.fromJson(Map<String, dynamic> json) =
      _$CoursePerformanceImpl.fromJson;

  @override
  String get courseId;
  @override
  String get courseTitle;
  @override
  int get totalEnrollments;
  @override
  int get completions;
  @override
  double get completionRate;
  @override
  double get averageProgress;
  @override
  double get averageScore;
  @override
  int get atRiskStudents;

  /// Create a copy of CoursePerformance
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CoursePerformanceImplCopyWith<_$CoursePerformanceImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

StudentCoursePerformance _$StudentCoursePerformanceFromJson(
  Map<String, dynamic> json,
) {
  return _StudentCoursePerformance.fromJson(json);
}

/// @nodoc
mixin _$StudentCoursePerformance {
  String get studentId => throw _privateConstructorUsedError;
  String get studentName => throw _privateConstructorUsedError;
  String? get studentEmail => throw _privateConstructorUsedError;
  double get progressPercent => throw _privateConstructorUsedError;
  DateTime get enrolledAt => throw _privateConstructorUsedError;
  DateTime? get lastAccessedAt => throw _privateConstructorUsedError;
  int get assessmentsTaken => throw _privateConstructorUsedError;
  double? get averageScore => throw _privateConstructorUsedError;
  bool get isAtRisk => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;

  /// Serializes this StudentCoursePerformance to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StudentCoursePerformance
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StudentCoursePerformanceCopyWith<StudentCoursePerformance> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StudentCoursePerformanceCopyWith<$Res> {
  factory $StudentCoursePerformanceCopyWith(
    StudentCoursePerformance value,
    $Res Function(StudentCoursePerformance) then,
  ) = _$StudentCoursePerformanceCopyWithImpl<$Res, StudentCoursePerformance>;
  @useResult
  $Res call({
    String studentId,
    String studentName,
    String? studentEmail,
    double progressPercent,
    DateTime enrolledAt,
    DateTime? lastAccessedAt,
    int assessmentsTaken,
    double? averageScore,
    bool isAtRisk,
    String status,
  });
}

/// @nodoc
class _$StudentCoursePerformanceCopyWithImpl<
  $Res,
  $Val extends StudentCoursePerformance
>
    implements $StudentCoursePerformanceCopyWith<$Res> {
  _$StudentCoursePerformanceCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StudentCoursePerformance
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentId = null,
    Object? studentName = null,
    Object? studentEmail = freezed,
    Object? progressPercent = null,
    Object? enrolledAt = null,
    Object? lastAccessedAt = freezed,
    Object? assessmentsTaken = null,
    Object? averageScore = freezed,
    Object? isAtRisk = null,
    Object? status = null,
  }) {
    return _then(
      _value.copyWith(
            studentId: null == studentId
                ? _value.studentId
                : studentId // ignore: cast_nullable_to_non_nullable
                      as String,
            studentName: null == studentName
                ? _value.studentName
                : studentName // ignore: cast_nullable_to_non_nullable
                      as String,
            studentEmail: freezed == studentEmail
                ? _value.studentEmail
                : studentEmail // ignore: cast_nullable_to_non_nullable
                      as String?,
            progressPercent: null == progressPercent
                ? _value.progressPercent
                : progressPercent // ignore: cast_nullable_to_non_nullable
                      as double,
            enrolledAt: null == enrolledAt
                ? _value.enrolledAt
                : enrolledAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            lastAccessedAt: freezed == lastAccessedAt
                ? _value.lastAccessedAt
                : lastAccessedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            assessmentsTaken: null == assessmentsTaken
                ? _value.assessmentsTaken
                : assessmentsTaken // ignore: cast_nullable_to_non_nullable
                      as int,
            averageScore: freezed == averageScore
                ? _value.averageScore
                : averageScore // ignore: cast_nullable_to_non_nullable
                      as double?,
            isAtRisk: null == isAtRisk
                ? _value.isAtRisk
                : isAtRisk // ignore: cast_nullable_to_non_nullable
                      as bool,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StudentCoursePerformanceImplCopyWith<$Res>
    implements $StudentCoursePerformanceCopyWith<$Res> {
  factory _$$StudentCoursePerformanceImplCopyWith(
    _$StudentCoursePerformanceImpl value,
    $Res Function(_$StudentCoursePerformanceImpl) then,
  ) = __$$StudentCoursePerformanceImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String studentId,
    String studentName,
    String? studentEmail,
    double progressPercent,
    DateTime enrolledAt,
    DateTime? lastAccessedAt,
    int assessmentsTaken,
    double? averageScore,
    bool isAtRisk,
    String status,
  });
}

/// @nodoc
class __$$StudentCoursePerformanceImplCopyWithImpl<$Res>
    extends
        _$StudentCoursePerformanceCopyWithImpl<
          $Res,
          _$StudentCoursePerformanceImpl
        >
    implements _$$StudentCoursePerformanceImplCopyWith<$Res> {
  __$$StudentCoursePerformanceImplCopyWithImpl(
    _$StudentCoursePerformanceImpl _value,
    $Res Function(_$StudentCoursePerformanceImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StudentCoursePerformance
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentId = null,
    Object? studentName = null,
    Object? studentEmail = freezed,
    Object? progressPercent = null,
    Object? enrolledAt = null,
    Object? lastAccessedAt = freezed,
    Object? assessmentsTaken = null,
    Object? averageScore = freezed,
    Object? isAtRisk = null,
    Object? status = null,
  }) {
    return _then(
      _$StudentCoursePerformanceImpl(
        studentId: null == studentId
            ? _value.studentId
            : studentId // ignore: cast_nullable_to_non_nullable
                  as String,
        studentName: null == studentName
            ? _value.studentName
            : studentName // ignore: cast_nullable_to_non_nullable
                  as String,
        studentEmail: freezed == studentEmail
            ? _value.studentEmail
            : studentEmail // ignore: cast_nullable_to_non_nullable
                  as String?,
        progressPercent: null == progressPercent
            ? _value.progressPercent
            : progressPercent // ignore: cast_nullable_to_non_nullable
                  as double,
        enrolledAt: null == enrolledAt
            ? _value.enrolledAt
            : enrolledAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        lastAccessedAt: freezed == lastAccessedAt
            ? _value.lastAccessedAt
            : lastAccessedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        assessmentsTaken: null == assessmentsTaken
            ? _value.assessmentsTaken
            : assessmentsTaken // ignore: cast_nullable_to_non_nullable
                  as int,
        averageScore: freezed == averageScore
            ? _value.averageScore
            : averageScore // ignore: cast_nullable_to_non_nullable
                  as double?,
        isAtRisk: null == isAtRisk
            ? _value.isAtRisk
            : isAtRisk // ignore: cast_nullable_to_non_nullable
                  as bool,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$StudentCoursePerformanceImpl implements _StudentCoursePerformance {
  const _$StudentCoursePerformanceImpl({
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.progressPercent,
    required this.enrolledAt,
    required this.lastAccessedAt,
    required this.assessmentsTaken,
    required this.averageScore,
    required this.isAtRisk,
    required this.status,
  });

  factory _$StudentCoursePerformanceImpl.fromJson(Map<String, dynamic> json) =>
      _$$StudentCoursePerformanceImplFromJson(json);

  @override
  final String studentId;
  @override
  final String studentName;
  @override
  final String? studentEmail;
  @override
  final double progressPercent;
  @override
  final DateTime enrolledAt;
  @override
  final DateTime? lastAccessedAt;
  @override
  final int assessmentsTaken;
  @override
  final double? averageScore;
  @override
  final bool isAtRisk;
  @override
  final String status;

  @override
  String toString() {
    return 'StudentCoursePerformance(studentId: $studentId, studentName: $studentName, studentEmail: $studentEmail, progressPercent: $progressPercent, enrolledAt: $enrolledAt, lastAccessedAt: $lastAccessedAt, assessmentsTaken: $assessmentsTaken, averageScore: $averageScore, isAtRisk: $isAtRisk, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StudentCoursePerformanceImpl &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.studentName, studentName) ||
                other.studentName == studentName) &&
            (identical(other.studentEmail, studentEmail) ||
                other.studentEmail == studentEmail) &&
            (identical(other.progressPercent, progressPercent) ||
                other.progressPercent == progressPercent) &&
            (identical(other.enrolledAt, enrolledAt) ||
                other.enrolledAt == enrolledAt) &&
            (identical(other.lastAccessedAt, lastAccessedAt) ||
                other.lastAccessedAt == lastAccessedAt) &&
            (identical(other.assessmentsTaken, assessmentsTaken) ||
                other.assessmentsTaken == assessmentsTaken) &&
            (identical(other.averageScore, averageScore) ||
                other.averageScore == averageScore) &&
            (identical(other.isAtRisk, isAtRisk) ||
                other.isAtRisk == isAtRisk) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    studentId,
    studentName,
    studentEmail,
    progressPercent,
    enrolledAt,
    lastAccessedAt,
    assessmentsTaken,
    averageScore,
    isAtRisk,
    status,
  );

  /// Create a copy of StudentCoursePerformance
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StudentCoursePerformanceImplCopyWith<_$StudentCoursePerformanceImpl>
  get copyWith =>
      __$$StudentCoursePerformanceImplCopyWithImpl<
        _$StudentCoursePerformanceImpl
      >(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StudentCoursePerformanceImplToJson(this);
  }
}

abstract class _StudentCoursePerformance implements StudentCoursePerformance {
  const factory _StudentCoursePerformance({
    required final String studentId,
    required final String studentName,
    required final String? studentEmail,
    required final double progressPercent,
    required final DateTime enrolledAt,
    required final DateTime? lastAccessedAt,
    required final int assessmentsTaken,
    required final double? averageScore,
    required final bool isAtRisk,
    required final String status,
  }) = _$StudentCoursePerformanceImpl;

  factory _StudentCoursePerformance.fromJson(Map<String, dynamic> json) =
      _$StudentCoursePerformanceImpl.fromJson;

  @override
  String get studentId;
  @override
  String get studentName;
  @override
  String? get studentEmail;
  @override
  double get progressPercent;
  @override
  DateTime get enrolledAt;
  @override
  DateTime? get lastAccessedAt;
  @override
  int get assessmentsTaken;
  @override
  double? get averageScore;
  @override
  bool get isAtRisk;
  @override
  String get status;

  /// Create a copy of StudentCoursePerformance
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StudentCoursePerformanceImplCopyWith<_$StudentCoursePerformanceImpl>
  get copyWith => throw _privateConstructorUsedError;
}

ContentEffectiveness _$ContentEffectivenessFromJson(Map<String, dynamic> json) {
  return _ContentEffectiveness.fromJson(json);
}

/// @nodoc
mixin _$ContentEffectiveness {
  String get lectureId => throw _privateConstructorUsedError;
  String get lectureTitle => throw _privateConstructorUsedError;
  String get sectionTitle => throw _privateConstructorUsedError;
  int get totalViews => throw _privateConstructorUsedError;
  double get averageCompletionRate => throw _privateConstructorUsedError;
  double get averageTimeSpent =>
      throw _privateConstructorUsedError; // in minutes
  int get dropOffCount =>
      throw _privateConstructorUsedError; // Students who didn't complete
  double get engagementScore => throw _privateConstructorUsedError;

  /// Serializes this ContentEffectiveness to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ContentEffectiveness
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ContentEffectivenessCopyWith<ContentEffectiveness> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ContentEffectivenessCopyWith<$Res> {
  factory $ContentEffectivenessCopyWith(
    ContentEffectiveness value,
    $Res Function(ContentEffectiveness) then,
  ) = _$ContentEffectivenessCopyWithImpl<$Res, ContentEffectiveness>;
  @useResult
  $Res call({
    String lectureId,
    String lectureTitle,
    String sectionTitle,
    int totalViews,
    double averageCompletionRate,
    double averageTimeSpent,
    int dropOffCount,
    double engagementScore,
  });
}

/// @nodoc
class _$ContentEffectivenessCopyWithImpl<
  $Res,
  $Val extends ContentEffectiveness
>
    implements $ContentEffectivenessCopyWith<$Res> {
  _$ContentEffectivenessCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ContentEffectiveness
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lectureId = null,
    Object? lectureTitle = null,
    Object? sectionTitle = null,
    Object? totalViews = null,
    Object? averageCompletionRate = null,
    Object? averageTimeSpent = null,
    Object? dropOffCount = null,
    Object? engagementScore = null,
  }) {
    return _then(
      _value.copyWith(
            lectureId: null == lectureId
                ? _value.lectureId
                : lectureId // ignore: cast_nullable_to_non_nullable
                      as String,
            lectureTitle: null == lectureTitle
                ? _value.lectureTitle
                : lectureTitle // ignore: cast_nullable_to_non_nullable
                      as String,
            sectionTitle: null == sectionTitle
                ? _value.sectionTitle
                : sectionTitle // ignore: cast_nullable_to_non_nullable
                      as String,
            totalViews: null == totalViews
                ? _value.totalViews
                : totalViews // ignore: cast_nullable_to_non_nullable
                      as int,
            averageCompletionRate: null == averageCompletionRate
                ? _value.averageCompletionRate
                : averageCompletionRate // ignore: cast_nullable_to_non_nullable
                      as double,
            averageTimeSpent: null == averageTimeSpent
                ? _value.averageTimeSpent
                : averageTimeSpent // ignore: cast_nullable_to_non_nullable
                      as double,
            dropOffCount: null == dropOffCount
                ? _value.dropOffCount
                : dropOffCount // ignore: cast_nullable_to_non_nullable
                      as int,
            engagementScore: null == engagementScore
                ? _value.engagementScore
                : engagementScore // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ContentEffectivenessImplCopyWith<$Res>
    implements $ContentEffectivenessCopyWith<$Res> {
  factory _$$ContentEffectivenessImplCopyWith(
    _$ContentEffectivenessImpl value,
    $Res Function(_$ContentEffectivenessImpl) then,
  ) = __$$ContentEffectivenessImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String lectureId,
    String lectureTitle,
    String sectionTitle,
    int totalViews,
    double averageCompletionRate,
    double averageTimeSpent,
    int dropOffCount,
    double engagementScore,
  });
}

/// @nodoc
class __$$ContentEffectivenessImplCopyWithImpl<$Res>
    extends _$ContentEffectivenessCopyWithImpl<$Res, _$ContentEffectivenessImpl>
    implements _$$ContentEffectivenessImplCopyWith<$Res> {
  __$$ContentEffectivenessImplCopyWithImpl(
    _$ContentEffectivenessImpl _value,
    $Res Function(_$ContentEffectivenessImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ContentEffectiveness
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lectureId = null,
    Object? lectureTitle = null,
    Object? sectionTitle = null,
    Object? totalViews = null,
    Object? averageCompletionRate = null,
    Object? averageTimeSpent = null,
    Object? dropOffCount = null,
    Object? engagementScore = null,
  }) {
    return _then(
      _$ContentEffectivenessImpl(
        lectureId: null == lectureId
            ? _value.lectureId
            : lectureId // ignore: cast_nullable_to_non_nullable
                  as String,
        lectureTitle: null == lectureTitle
            ? _value.lectureTitle
            : lectureTitle // ignore: cast_nullable_to_non_nullable
                  as String,
        sectionTitle: null == sectionTitle
            ? _value.sectionTitle
            : sectionTitle // ignore: cast_nullable_to_non_nullable
                  as String,
        totalViews: null == totalViews
            ? _value.totalViews
            : totalViews // ignore: cast_nullable_to_non_nullable
                  as int,
        averageCompletionRate: null == averageCompletionRate
            ? _value.averageCompletionRate
            : averageCompletionRate // ignore: cast_nullable_to_non_nullable
                  as double,
        averageTimeSpent: null == averageTimeSpent
            ? _value.averageTimeSpent
            : averageTimeSpent // ignore: cast_nullable_to_non_nullable
                  as double,
        dropOffCount: null == dropOffCount
            ? _value.dropOffCount
            : dropOffCount // ignore: cast_nullable_to_non_nullable
                  as int,
        engagementScore: null == engagementScore
            ? _value.engagementScore
            : engagementScore // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ContentEffectivenessImpl implements _ContentEffectiveness {
  const _$ContentEffectivenessImpl({
    required this.lectureId,
    required this.lectureTitle,
    required this.sectionTitle,
    required this.totalViews,
    required this.averageCompletionRate,
    required this.averageTimeSpent,
    required this.dropOffCount,
    required this.engagementScore,
  });

  factory _$ContentEffectivenessImpl.fromJson(Map<String, dynamic> json) =>
      _$$ContentEffectivenessImplFromJson(json);

  @override
  final String lectureId;
  @override
  final String lectureTitle;
  @override
  final String sectionTitle;
  @override
  final int totalViews;
  @override
  final double averageCompletionRate;
  @override
  final double averageTimeSpent;
  // in minutes
  @override
  final int dropOffCount;
  // Students who didn't complete
  @override
  final double engagementScore;

  @override
  String toString() {
    return 'ContentEffectiveness(lectureId: $lectureId, lectureTitle: $lectureTitle, sectionTitle: $sectionTitle, totalViews: $totalViews, averageCompletionRate: $averageCompletionRate, averageTimeSpent: $averageTimeSpent, dropOffCount: $dropOffCount, engagementScore: $engagementScore)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ContentEffectivenessImpl &&
            (identical(other.lectureId, lectureId) ||
                other.lectureId == lectureId) &&
            (identical(other.lectureTitle, lectureTitle) ||
                other.lectureTitle == lectureTitle) &&
            (identical(other.sectionTitle, sectionTitle) ||
                other.sectionTitle == sectionTitle) &&
            (identical(other.totalViews, totalViews) ||
                other.totalViews == totalViews) &&
            (identical(other.averageCompletionRate, averageCompletionRate) ||
                other.averageCompletionRate == averageCompletionRate) &&
            (identical(other.averageTimeSpent, averageTimeSpent) ||
                other.averageTimeSpent == averageTimeSpent) &&
            (identical(other.dropOffCount, dropOffCount) ||
                other.dropOffCount == dropOffCount) &&
            (identical(other.engagementScore, engagementScore) ||
                other.engagementScore == engagementScore));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    lectureId,
    lectureTitle,
    sectionTitle,
    totalViews,
    averageCompletionRate,
    averageTimeSpent,
    dropOffCount,
    engagementScore,
  );

  /// Create a copy of ContentEffectiveness
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ContentEffectivenessImplCopyWith<_$ContentEffectivenessImpl>
  get copyWith =>
      __$$ContentEffectivenessImplCopyWithImpl<_$ContentEffectivenessImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ContentEffectivenessImplToJson(this);
  }
}

abstract class _ContentEffectiveness implements ContentEffectiveness {
  const factory _ContentEffectiveness({
    required final String lectureId,
    required final String lectureTitle,
    required final String sectionTitle,
    required final int totalViews,
    required final double averageCompletionRate,
    required final double averageTimeSpent,
    required final int dropOffCount,
    required final double engagementScore,
  }) = _$ContentEffectivenessImpl;

  factory _ContentEffectiveness.fromJson(Map<String, dynamic> json) =
      _$ContentEffectivenessImpl.fromJson;

  @override
  String get lectureId;
  @override
  String get lectureTitle;
  @override
  String get sectionTitle;
  @override
  int get totalViews;
  @override
  double get averageCompletionRate;
  @override
  double get averageTimeSpent; // in minutes
  @override
  int get dropOffCount; // Students who didn't complete
  @override
  double get engagementScore;

  /// Create a copy of ContentEffectiveness
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ContentEffectivenessImplCopyWith<_$ContentEffectivenessImpl>
  get copyWith => throw _privateConstructorUsedError;
}
