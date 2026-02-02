import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/job_model.dart';

final jobRepositoryProvider = Provider(
  (ref) => JobRepository(Supabase.instance.client),
);

final featuredJobsProvider = FutureProvider<List<Job>>((ref) async {
  return ref.read(jobRepositoryProvider).getFeaturedJobs();
});

final allJobsProvider = FutureProvider<List<Job>>((ref) async {
  return ref.read(jobRepositoryProvider).getAllJobs();
});

class JobRepository {
  final SupabaseClient _supabase;

  JobRepository(this._supabase);

  Future<List<Job>> getFeaturedJobs() async {
    try {
      final response = await _supabase
          .from('jobs')
          .select('*, organization:organizations(name, logo_url)')
          .eq('status', 'open')
          .eq('is_featured', true)
          .order('created_at', ascending: false)
          .limit(5);

      return (response as List).map((e) => Job.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Error fetching featured jobs: $e');
    }
  }

  Future<List<Job>> getAllJobs() async {
    try {
      final response = await _supabase
          .from('jobs')
          .select('*, organization:organizations(name, logo_url)')
          .eq('status', 'open')
          .order('created_at', ascending: false);

      return (response as List).map((e) => Job.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Error fetching jobs: $e');
    }
  }

  Future<void> applyForJob(String jobId, String studentId) async {
    try {
      await _supabase.from('job_applications').insert({
        'job_id': jobId,
        'student_id': studentId,
        'status': 'applied',
      });
    } catch (e) {
      if (e.toString().contains('duplicate key')) {
        throw Exception('You have already applied for this job.');
      }
      throw Exception('Error applying for job: $e');
    }
  }
}
