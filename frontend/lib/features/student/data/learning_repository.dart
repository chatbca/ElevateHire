import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/learning_course.dart';

// Provider
final learningRepositoryProvider = Provider<SupabaseLearningRepository>((ref) {
  return SupabaseLearningRepository();
});

final allCoursesProvider = FutureProvider<List<LearningCourse>>((ref) async {
  return ref.read(learningRepositoryProvider).getAllCourses();
});

final myLearningProvider = FutureProvider<List<LearningCourse>>((ref) async {
  return ref.read(learningRepositoryProvider).getMyCourses();
});

class SupabaseLearningRepository {
  final _client = Supabase.instance.client;

  Future<List<LearningCourse>> getAllCourses() async {
    try {
      final response = await _client
          .from('learning_courses')
          .select(
            '*, sections:learning_course_sections(*, lectures:learning_course_lectures(*))',
          )
          .eq('is_published', true)
          .order('created_at', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      return data
          .map((json) => LearningCourse.fromJson(json))
          .toList()
          .cast<LearningCourse>();
    } catch (e) {
      print('Error fetching courses: $e');
      return [];
    }
  }

  Future<List<LearningCourse>> getMyCourses() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      // 1. Get enrolled course IDs
      final enrollments = await _client
          .from('student_course_enrollments')
          .select('course_id, progress_percent')
          .eq('student_id', userId);

      if ((enrollments as List).isEmpty) return [];

      final courseIds = enrollments.map((e) => e['course_id']).toList();

      // 2. Fetch course details
      final response = await _client
          .from('learning_courses')
          .select(
            '*, sections:learning_course_sections(*, lectures:learning_course_lectures(*))',
          )
          .filter('id', 'in', courseIds);

      final courses = (response as List)
          .map((json) {
            final course = LearningCourse.fromJson(json);
            // Attach progress if needed
            return course.copyWith(isEnrolled: true);
          })
          .toList()
          .cast<LearningCourse>();

      return courses;
    } catch (e) {
      print('Error fetching my courses: $e');
      return [];
    }
  }

  Future<LearningCourse> getCourseById(String id) async {
    final response = await _client
        .from('learning_courses')
        .select(
          '*, sections:learning_course_sections(*, lectures:learning_course_lectures(*))',
        )
        .eq('id', id)
        .single();
    return LearningCourse.fromJson(response);
  }

  Future<void> addCourse(LearningCourse course) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not logged in');

    // 1. Insert Course
    final courseData = course.toJson();
    courseData['provider_id'] = userId;
    courseData['is_published'] = true;

    final courseRes = await _client
        .from('learning_courses')
        .insert(courseData)
        .select('id')
        .single();

    final courseId = courseRes['id'];

    // 2. Insert Sections & Lectures
    for (var i = 0; i < course.sections.length; i++) {
      final section = course.sections[i];
      final sectionRes = await _client
          .from('learning_course_sections')
          .insert({
            'course_id': courseId,
            'title': section.title,
            'order_index': i,
          })
          .select('id')
          .single();

      final sectionId = sectionRes['id'];

      for (var j = 0; j < section.lectures.length; j++) {
        final lecture = section.lectures[j];
        await _client.from('learning_course_lectures').insert({
          'section_id': sectionId,
          'title': lecture.title,
          'content_type': lecture.type,
          'duration_minutes': lecture.durationMinutes,
          'order_index': j,
        });
      }
    }
  }

  Future<void> updateCourse(LearningCourse course) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not logged in');

    // 1. Update Course Details
    final courseData = course.toJson();
    // Remove fields that shouldn't be updated or are managed elsewhere
    courseData.remove('id');
    courseData.remove('created_at');
    courseData.remove('provider_id'); // Keep original provider

    await _client
        .from('learning_courses')
        .update(courseData)
        .eq('id', course.id);

    // 2. Handle Sections & Lectures (Simple Add/Update strategy)
    // For now, we will UPSERT sections and lectures.
    // Ideally, we'd handle deletions, but that risks deleting user progress.

    for (var i = 0; i < course.sections.length; i++) {
      final section = course.sections[i];

      // If ID is numeric/temp (from DateTime), it's new. Use insert.
      // If ID is UUID (from DB), usage depends.
      // Supabase 'upsert' works if we provide the primary key.

      final sectionData = {
        'course_id': course.id,
        'title': section.title,
        'order_index': i,
      };

      // Check if it's a real UUID (simple length check or try-catch)
      // Assuming existing IDs are valid UUIDs, new ones are timestamps.
      bool isNewSection =
          section.id.length < 20; // Timestamp is usually ~13 digits

      dynamic sectionId = section.id;

      if (isNewSection) {
        final res = await _client
            .from('learning_course_sections')
            .insert(sectionData)
            .select('id')
            .single();
        sectionId = res['id'];

        // Insert all lectures for this new section
        for (var j = 0; j < section.lectures.length; j++) {
          final lecture = section.lectures[j];
          await _client.from('learning_course_lectures').insert({
            'section_id': sectionId,
            'title': lecture.title,
            'content_type': lecture.type,
            'duration_minutes': lecture.durationMinutes,
            'order_index': j,
          });
        }
      } else {
        // Existing section - Update title/order
        await _client
            .from('learning_course_sections')
            .update(sectionData)
            .eq('id', sectionId);

        // Handle Lectures in existing section
        for (var j = 0; j < section.lectures.length; j++) {
          final lecture = section.lectures[j];
          bool isNewLecture = lecture.id.length < 20;

          if (isNewLecture) {
            await _client.from('learning_course_lectures').insert({
              'section_id': sectionId,
              'title': lecture.title,
              'content_type': lecture.type,
              'duration_minutes': lecture.durationMinutes,
              'order_index': j,
            });
          } else {
            // Update existing
            await _client
                .from('learning_course_lectures')
                .update({
                  'title': lecture.title,
                  'duration_minutes': lecture.durationMinutes,
                  'order_index': j,
                })
                .eq('id', lecture.id);
          }
        }
      }
    }
  }

  Future<void> enrollInCourse(String courseId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not logged in');

    try {
      await _client.from('student_course_enrollments').insert({
        'student_id': userId,
        'course_id': courseId,
        'progress_percent': 0,
      });
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        // User already enrolled, treat as success
        return;
      }
      rethrow;
    }
  }
}
