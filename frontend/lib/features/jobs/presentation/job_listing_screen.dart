import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/theme/app_theme.dart';
import '../data/job_repository.dart';
import '../domain/job_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'video_interview_screen.dart';
import 'application_timeline_screen.dart';

class JobListingScreen extends ConsumerStatefulWidget {
  const JobListingScreen({super.key});

  @override
  ConsumerState<JobListingScreen> createState() => _JobListingScreenState();
}

class _JobListingScreenState extends ConsumerState<JobListingScreen> {
  String _sortBy = 'newest'; // 'newest' or 'applied'
  Map<String, dynamic> _applications = {}; // map jobId -> application data
  bool _isLoadingApplied = true;

  @override
  void initState() {
    super.initState();
    _loadAppliedJobs();
  }

  Future<void> _loadAppliedJobs() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      final response = await Supabase.instance.client
          .from('job_applications')
          .select('id, job_id, status, current_round')
          .eq('student_id', userId);

      setState(() {
        _applications = {
          for (var item in response)
            if (item['job_id'] != null) item['job_id'].toString(): item,
        };
        _isLoadingApplied = false;
      });
    } catch (e) {
      debugPrint('Error loading applied jobs: $e');
      setState(() => _isLoadingApplied = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobsAsync = ref.watch(allJobsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Available Jobs',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // Sorting chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              children: [
                Text(
                  'Sort by:',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(width: 12),
                _buildSortChip('Newest', 'newest', Icons.access_time),
                const SizedBox(width: 8),
                _buildSortChip(
                  'Applied',
                  'applied',
                  Icons.check_circle_outline,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Jobs list
          Expanded(
            child: jobsAsync.when(
              data: (jobs) {
                // Apply sorting
                List<Job> sortedJobs = List.from(jobs);
                if (_sortBy == 'applied') {
                  sortedJobs = sortedJobs
                      .where((j) => _applications.containsKey(j.id))
                      .toList();
                }
                // Newest is default from API

                if (sortedJobs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _sortBy == 'applied'
                              ? Icons.check_circle_outline
                              : Icons.work_off_outlined,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _sortBy == 'applied'
                              ? 'You haven\'t applied to any jobs yet.'
                              : 'No jobs available right now.',
                          style: GoogleFonts.outfit(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(allJobsProvider);
                    await _loadAppliedJobs();
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: sortedJobs.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) =>
                        _buildJobCard(sortedJobs[index]),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip(String label, String value, IconData icon) {
    final isSelected = _sortBy == value;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isSelected ? Colors.white : AppTheme.primaryColor,
          ),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _sortBy = value);
      },
      selectedColor: AppTheme.primaryColor,
      checkmarkColor: Colors.white,
      labelStyle: GoogleFonts.outfit(
        color: isSelected ? Colors.white : Colors.grey[800],
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      backgroundColor: Colors.grey[100],
      side: BorderSide.none,
    );
  }

  Widget _buildJobCard(Job job) {
    final application = _applications[job.id];
    final hasApplied = application != null;
    final status = application?['status'] as String?;
    final round = application?['current_round'] as int?;

    Color statusColor = Colors.grey;
    String statusText = 'APPLIED';

    if (hasApplied) {
      if (status == 'in_progress') {
        statusText = 'ROUND $round';
        statusColor = Colors.orange;
      } else if (status == 'selected') {
        statusText = 'SELECTED';
        statusColor = Colors.green;
      } else if (status == 'rejected') {
        statusText = 'REJECTED';
        statusColor = Colors.red;
      } else if (status == 'shortlisted') {
        statusText = 'SHORTLISTED';
        statusColor = Colors.amber;
      } else {
        statusText = 'APPLIED';
        statusColor = Colors.blue;
      }
    }

    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasApplied
                  ? statusColor.withOpacity(0.5)
                  : Colors.grey[200]!,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: job.organization?['logo_url'] != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              job.organization!['logo_url'],
                              fit: BoxFit.cover,
                            ),
                          )
                        : Icon(Icons.business, color: Colors.grey[400]),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          job.organization?['name'] ?? 'Unknown Company',
                          style: GoogleFonts.outfit(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (job.jobType != null)
                              _buildTag(job.jobType!, Colors.blue),
                            if (job.location != null)
                              _buildTag(job.location!, Colors.purple),
                            if (job.salaryRange != null &&
                                job.salaryRange!.isNotEmpty)
                              _buildTag(job.salaryRange!, Colors.green),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                job.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(color: Colors.grey[700]),
              ),
              const SizedBox(height: 16),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Posted ${timeago.format(job.createdAt, locale: 'en_short')}',
                    style: GoogleFonts.outfit(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                  hasApplied
                      ? OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ApplicationTimelineScreen(
                                  applicationId: application!['id'],
                                ),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.visibility,
                            color: statusColor,
                            size: 18,
                          ),
                          label: Text(
                            'View Status',
                            style: GoogleFonts.outfit(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: statusColor.withOpacity(0.5),
                            ),
                          ),
                        )
                      : FilledButton(
                          onPressed: () => _applyForJob(job),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            'Apply Now',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                ],
              ),
            ],
          ),
        ),
        // APPLIED badge
        if (hasApplied)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(8),
                ),
              ),
              child: Text(
                statusText,
                style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTag(String text, MaterialColor color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Future<void> _applyForJob(Job job) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please login to apply')));
      return;
    }

    // 1. Show Confirmation Dialog
    final shouldProceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Apply for ${job.title}',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (job.organization?['name'] != null)
                Text(
                  job.organization!['name'],
                  style: GoogleFonts.outfit(
                    color: Colors.grey[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: 16),

              // Role Description
              Text(
                'Role Description:',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(job.description, style: GoogleFonts.outfit(fontSize: 14)),
              const SizedBox(height: 16),

              // Requirements
              if (job.requirements != null && job.requirements!.isNotEmpty) ...[
                Text(
                  'Requirements:',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  job.requirements!,
                  style: GoogleFonts.outfit(fontSize: 14),
                ),
                const SizedBox(height: 16),
              ],

              // Job Details Grid
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  children: [
                    if (job.jobType != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.work_outline,
                              size: 16,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Type: ${job.jobType}',
                              style: GoogleFonts.outfit(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    if (job.location != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: Colors.purple,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Location: ${job.location}',
                              style: GoogleFonts.outfit(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    if (job.salaryRange != null)
                      Row(
                        children: [
                          const Icon(
                            Icons.attach_money,
                            size: 16,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Salary: ${job.salaryRange}',
                            style: GoogleFonts.outfit(fontSize: 13),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Screening Questions Check
              if (job.screeningQuestions != null &&
                  job.screeningQuestions!.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.videocam,
                            color: Colors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Video Interview Required',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              color: Colors.amber[900],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You will be asked to record answers for ${job.screeningQuestions!.length} question(s).',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // No video interview
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.description_outlined,
                        color: Colors.blue,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Standard Application (Resume & Profile)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
            child: Text(
              job.screeningQuestions != null &&
                      job.screeningQuestions!.isNotEmpty
                  ? 'Start Interview'
                  : 'Submit Application',
            ),
          ),
        ],
      ),
    );

    if (shouldProceed != true) return;

    try {
      // 2. Check for video interview
      if (job.screeningQuestions != null &&
          job.screeningQuestions!.isNotEmpty) {
        final completed = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoInterviewScreen(
              jobId: job.id,
              questions: job.screeningQuestions!,
            ),
          ),
        );

        if (completed == true) {
          // Application submitted in VideoScreen
          return;
        } else {
          // User cancelled interview
          return;
        }
      }

      // 3. Standard Application (if no video)
      await ref.read(jobRepositoryProvider).applyForJob(job.id, user.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Application submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        String message = e.toString().replaceAll('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.orange),
        );
      }
    }
  }
}
