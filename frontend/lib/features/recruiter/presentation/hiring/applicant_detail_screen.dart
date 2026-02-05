import 'package:flutter/material.dart';
import 'dart:convert'; // Added for jsonDecode
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../jobs/data/hiring_pipeline_repository.dart';
import '../../../jobs/domain/job_application.dart';
import '../../../jobs/domain/job_round.dart';
import '../../../jobs/domain/round_submission.dart';

class ApplicantDetailScreen extends ConsumerStatefulWidget {
  final String applicationId;

  const ApplicantDetailScreen({super.key, required this.applicationId});

  @override
  ConsumerState<ApplicantDetailScreen> createState() =>
      _ApplicantDetailScreenState();
}

class _ApplicantDetailScreenState extends ConsumerState<ApplicantDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  JobApplication? _application;
  List<JobRound>? _rounds;
  List<RoundSubmission>? _submissions;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final repo = ref.read(hiringPipelineProvider);
      final app = await repo.getApplicationDetail(widget.applicationId);
      final rounds = await repo.getJobRounds(app.jobId);
      final submissions = await repo.getApplicationSubmissions(
        widget.applicationId,
      );

      setState(() {
        _application = app;
        _rounds = rounds;
        _submissions = submissions;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _application?.student?['full_name'] ?? 'Applicant',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600),
          unselectedLabelColor: Colors.grey,
          labelColor: AppTheme.primaryColor,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'Profile'),
            Tab(text: 'Submissions'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _application == null
          ? const Center(child: Text('Application not found'))
          : TabBarView(
              controller: _tabController,
              children: [_buildProfileTab(), _buildSubmissionsTab()],
            ),
      bottomNavigationBar: _application != null && _application!.isActive
          ? _buildActionBar()
          : null,
    );
  }

  Widget _buildProfileTab() {
    final student = _application!.student;
    if (student == null) {
      return const Center(child: Text('Student profile not available'));
    }

    final profilePhoto =
        student['profile_photo_url'] ??
        student['profile_image_url'] ??
        student['avatar_url'];
    final skills = _parseList(student['skills']);
    final projects = _parseList(student['projects']);
    final academicHistory = _parseList(student['academic_history']);
    final achievements = _parseList(student['achievements']);
    final videoResponses =
        _application!.videoResponses ?? _parseList(student['video_responses']);
    final posts = _parseList(student['posts']);

    // Fallback to student profile resume if application doesn't have one
    final resumeUrl = _application!.resumeUrl ?? student['resume_url'];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 24,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Header Section (Resume Header) ---
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (student['full_name'] ?? 'Candidate Name')
                              .toUpperCase(),
                          style: GoogleFonts.merriweather(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          student['headline'] ??
                              student['job_title'] ??
                              'Aspiring Professional',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Contact Info
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            if (student['email'] != null)
                              _buildResumeContactItem(
                                Icons.email_outlined,
                                student['email'],
                              ),
                            if (student['phone'] != null)
                              _buildResumeContactItem(
                                Icons.phone_outlined,
                                student['phone'],
                              ),
                            if (student['address'] != null)
                              _buildResumeContactItem(
                                Icons.location_on_outlined,
                                student['address'],
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Social Links
                        Wrap(
                          spacing: 12,
                          children: [
                            if (student['linkedin_url'] != null)
                              _buildSocialButton(
                                'LinkedIn',
                                student['linkedin_url'],
                                Colors.blue[800]!,
                              ),
                            if (student['github_url'] != null)
                              _buildSocialButton(
                                'GitHub',
                                student['github_url'],
                                Colors.black87,
                              ),
                            if (student['portfolio_url'] != null)
                              _buildSocialButton(
                                'Portfolio',
                                student['portfolio_url'],
                                Colors.teal,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey[200]!, width: 2),
                      image: profilePhoto != null
                          ? DecorationImage(
                              image: NetworkImage(profilePhoto),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: profilePhoto == null
                        ? Center(
                            child: Text(
                              (student['full_name'] ?? '?')
                                  .substring(0, 1)
                                  .toUpperCase(),
                              style: GoogleFonts.merriweather(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[400],
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),

              const SizedBox(height: 32),
              const Divider(thickness: 1, color: Colors.black12),
              const SizedBox(height: 32),

              // --- Resume PDF Link ---
              if (resumeUrl != null && resumeUrl.isNotEmpty) ...[
                _buildResumeSectionTitle('RESUME DOCUMENT'),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => _openResume(resumeUrl),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: AppTheme.primaryColor.withOpacity(0.05),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.picture_as_pdf,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'View Attached Resume',
                          style: GoogleFonts.outfit(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.open_in_new,
                          size: 16,
                          color: AppTheme.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ] else ...[
                _buildResumeSectionTitle('RESUME DOCUMENT'),
                const SizedBox(height: 8),
                Text(
                  'No resume attached.',
                  style: GoogleFonts.outfit(
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 32),
              ],

              // --- Video Responses ---
              if (videoResponses.isNotEmpty) ...[
                _buildResumeSectionTitle('VIDEO INTRODUCTION'),
                const SizedBox(height: 16),
                SizedBox(
                  height: 180,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: videoResponses.length,
                    itemBuilder: (context, index) {
                      final video = videoResponses[index];
                      // Hande both 'video_url' and 'url' keys
                      final videoUrl = video['video_url'] ?? video['url'];
                      final question = video['question'] ?? 'Introduction';

                      if (videoUrl == null) return const SizedBox.shrink();

                      return Container(
                        width: 200,
                        margin: const EdgeInsets.only(right: 16),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.play_circle_outline,
                                  color: Colors.white,
                                  size: 48,
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Text(
                                    question,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _playVideo(videoUrl),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
              ],

              // --- About ---
              _buildResumeSectionTitle('PROFESSIONAL SUMMARY'),
              const SizedBox(height: 12),
              Text(
                student['bio'] ??
                    student['about'] ??
                    'No professional summary provided.',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  height: 1.6,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 32),

              // --- Skills ---
              _buildResumeSectionTitle('SKILLS'),
              const SizedBox(height: 16),
              if (skills.isNotEmpty)
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: skills.map<Widget>((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Text(
                        skill.toString(),
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[800],
                        ),
                      ),
                    );
                  }).toList(),
                )
              else
                Text(
                  'No skills listed.',
                  style: GoogleFonts.outfit(
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              const SizedBox(height: 32),

              // --- Projects ---
              _buildResumeSectionTitle('PROJECTS'),
              const SizedBox(height: 16),
              if (projects.isNotEmpty)
                ...projects.map(
                  (project) => Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              project['title'] ?? project['name'] ?? 'Project',
                              style: GoogleFonts.merriweather(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            if (project['url'] != null ||
                                project['project_url'] != null)
                              IconButton(
                                icon: const Icon(
                                  Icons.link,
                                  size: 20,
                                  color: Colors.blue,
                                ),
                                onPressed: () => _openUrl(
                                  project['url'] ?? project['project_url'],
                                ),
                                tooltip: 'View Project',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        if (project['description'] != null)
                          Text(
                            project['description'],
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              height: 1.5,
                              color: Colors.grey[700],
                            ),
                          ),
                        if (project['technologies'] != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Tech: ${(_parseList(project['technologies'])).join(", ")}',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              else
                Text(
                  'No projects listed.',
                  style: GoogleFonts.outfit(
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              const SizedBox(height: 32),

              // --- Posts ---
              _buildResumeSectionTitle('POSTS'),
              const SizedBox(height: 16),
              if (posts.isNotEmpty)
                ...posts.map(
                  (post) => Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (post['content'] != null)
                          Text(
                            post['content'],
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              height: 1.5,
                              color: Colors.grey[800],
                            ),
                          ),
                        const SizedBox(height: 8),
                        if (post['image_urls'] != null &&
                            (post['image_urls'] as List).isNotEmpty)
                          Container(
                            height: 200,
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: NetworkImage(
                                  (post['image_urls'] as List)[0],
                                ),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        Text(
                          'Posted on ${_formatDate(post['created_at'])}',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Text(
                  'No posts shared.',
                  style: GoogleFonts.outfit(
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              const SizedBox(height: 32),

              // --- Education ---
              _buildResumeSectionTitle('EDUCATION'),
              const SizedBox(height: 16),
              if (academicHistory.isNotEmpty)
                ...academicHistory.map(
                  (edu) => Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 4, right: 12),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                edu['degree'] ?? edu['course'] ?? 'Degree',
                                style: GoogleFonts.merriweather(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                edu['institution'] ?? edu['college'] ?? '',
                                style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  color: Colors.black87,
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    edu['year']?.toString() ??
                                        edu['duration'] ??
                                        '',
                                    style: GoogleFonts.outfit(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  if (edu['score'] != null ||
                                      edu['cgpa'] != null)
                                    Text(
                                      'Grade: ${edu['score'] ?? edu['cgpa']}',
                                      style: GoogleFonts.outfit(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Text(
                  'No academic history listed.',
                  style: GoogleFonts.outfit(
                    color: Colors.grey[500],
                    fontStyle: FontStyle.italic,
                  ),
                ),

              // --- Achievements ---
              if (achievements.isNotEmpty) ...[
                const SizedBox(height: 32),
                _buildResumeSectionTitle('ACHIEVEMENTS'),
                const SizedBox(height: 16),
                ...achievements.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.star_outline,
                          size: 18,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title'] ?? item.toString(),
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (item is Map && item['description'] != null)
                                Text(
                                  item['description'],
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    color: Colors.grey[600],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResumeSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.grey[500],
          ),
        ),
        const SizedBox(height: 4),
        Container(width: 40, height: 3, color: AppTheme.primaryColor),
      ],
    );
  }

  Widget _buildResumeContactItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.outfit(fontSize: 13, color: Colors.grey[800]),
        ),
      ],
    );
  }

  Widget _buildInitialAvatar(Map<String, dynamic> student) {
    return Container(
      color: AppTheme.primaryColor.withOpacity(0.2),
      child: Center(
        child: Text(
          (student['full_name'] ?? 'U')[0].toUpperCase(),
          style: GoogleFonts.outfit(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildContactChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton(String label, String url, Color color) {
    IconData icon;
    switch (label.toLowerCase()) {
      case 'linkedin':
        icon = Icons.work;
        break;
      case 'github':
        icon = Icons.code;
        break;
      case 'portfolio':
        icon = Icons.language;
        break;
      default:
        icon = Icons.link;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: OutlinedButton.icon(
        onPressed: () => _openUrl(url),
        icon: Icon(icon, size: 18, color: color),
        label: Text(label, style: TextStyle(color: color)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color.withOpacity(0.5)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
    );
  }

  Future<void> _openResume(String url) async {
    await _openUrl(url);
  }

  Future<void> _openUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error opening URL: $e');
    }
  }

  Widget _buildSubmissionsTab() {
    if (_rounds == null || _rounds!.isEmpty) {
      return const Center(child: Text('No rounds defined for this job'));
    }

    // Sort rounds by number
    final rounds = List<JobRound>.from(_rounds!)
      ..sort((a, b) => a.roundNumber.compareTo(b.roundNumber));

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: rounds.length,
      itemBuilder: (context, index) {
        final round = rounds[index];
        final submission = _submissions?.firstWhere(
          (s) => s.roundId == round.id,
          orElse: () => RoundSubmission(
            id: '',
            applicationId: '',
            roundId: '',
            submittedAt: DateTime(1970),
            status: 'unknown',
            submissionType: 'none',
          ),
        );

        final hasSubmission =
            submission != null && submission.status != 'unknown';
        final isCurrentRound =
            _application != null &&
            _application!.currentRound == round.roundNumber;
        final isPastRound =
            _application != null &&
            _application!.currentRound > round.roundNumber;
        final isUpcoming =
            _application != null &&
            _application!.currentRound < round.roundNumber;

        // Determine step status
        Color statusColor;
        String statusText;
        IconData statusIcon;

        if (hasSubmission) {
          statusColor = submission.status == 'passed'
              ? Colors.green
              : submission.status == 'failed'
              ? Colors.red
              : Colors.orange;
          statusText = submission.status.toUpperCase();
          statusIcon = submission.status == 'passed'
              ? Icons.check_circle
              : submission.status == 'failed'
              ? Icons.cancel
              : Icons.access_time_filled;
        } else if (isCurrentRound) {
          statusColor = Colors.blue;
          statusText = 'IN PROGRESS';
          statusIcon = Icons.play_circle_fill;
        } else if (isPastRound) {
          statusColor = Colors.grey;
          statusText = 'SKIPPED';
          statusIcon = Icons.skip_next;
        } else {
          statusColor = Colors.grey[300]!;
          statusText = 'UPCOMING';
          statusIcon = Icons.lock_outline;
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline Line & Dot
              Column(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: hasSubmission || isCurrentRound
                          ? statusColor.withOpacity(0.1)
                          : Colors.grey[100],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: hasSubmission || isCurrentRound
                            ? statusColor
                            : Colors.grey[300]!,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      statusIcon,
                      size: 16,
                      color: hasSubmission || isCurrentRound
                          ? statusColor
                          : Colors.grey[400],
                    ),
                  ),
                  if (index != rounds.length - 1)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: isPastRound || (isCurrentRound && hasSubmission)
                            ? AppTheme.primaryColor.withOpacity(0.3)
                            : Colors.grey[200],
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCurrentRound
                                ? Colors.blue.withOpacity(0.3)
                                : Colors.grey[200]!,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Round ${round.roundNumber}: ${round.title}',
                                        style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: isUpcoming
                                              ? Colors.grey[500]
                                              : Colors.black87,
                                        ),
                                      ),
                                      if (hasSubmission)
                                        Text(
                                          'Submitted: ${_formatDate(submission.submittedAt.toIso8601String())}',
                                          style: GoogleFonts.outfit(
                                            fontSize: 12,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  enabled: hasSubmission,
                                  onSelected: (value) {
                                    if (submission != null) {
                                      _evaluateSubmission(submission.id, value);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'pass',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                            size: 18,
                                          ),
                                          SizedBox(width: 8),
                                          Text('Mark as Passed'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'fail',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.cancel,
                                            color: Colors.red,
                                            size: 18,
                                          ),
                                          SizedBox(width: 8),
                                          Text('Mark as Failed'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'reviewed',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.visibility,
                                            color: Colors.blue,
                                            size: 18,
                                          ),
                                          SizedBox(width: 8),
                                          Text('Mark as Reviewed'),
                                        ],
                                      ),
                                    ),
                                  ],
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          statusText,
                                          style: GoogleFonts.outfit(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: statusColor,
                                          ),
                                        ),
                                        if (hasSubmission &&
                                            submission.status == 'pending') ...[
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.arrow_drop_down,
                                            size: 12,
                                            color: statusColor,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (isCurrentRound && !hasSubmission) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.blue[100]!),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.info_outline,
                                          size: 16,
                                          color: Colors.blue,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Candidate Task',
                                          style: GoogleFonts.outfit(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            color: Colors.blue[900],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      round.instructions ??
                                          'No specific instructions provided.',
                                      style: GoogleFonts.outfit(
                                        fontSize: 13,
                                        color: Colors.blue[800],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (hasSubmission) ...[
                              const SizedBox(height: 16),
                              if (submission.textResponse != null)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    submission.textResponse!,
                                    style: GoogleFonts.outfit(fontSize: 14),
                                  ),
                                ),
                              if (submission.fileUrls != null &&
                                  submission.fileUrls!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                ...submission.fileUrls!.map(
                                  (url) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: OutlinedButton.icon(
                                      onPressed: () => _openUrl(url),
                                      icon: const Icon(
                                        Icons.description,
                                        size: 16,
                                      ),
                                      label: Text(
                                        'View Attachment',
                                        style: GoogleFonts.outfit(fontSize: 12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              if (submission.videoUrl != null) ...[
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      _playVideo(submission.videoUrl!),
                                  icon: const Icon(
                                    Icons.play_circle_outline,
                                    size: 16,
                                  ),
                                  label: Text(
                                    'Watch Video',
                                    style: GoogleFonts.outfit(fontSize: 12),
                                  ),
                                ),
                              ],
                              if (submission.codingResponse != null) ...[
                                const SizedBox(height: 8),
                                Builder(
                                  builder: (context) {
                                    final response = submission.codingResponse!;
                                    final isQuiz =
                                        response['type'] == 'quiz_result';

                                    return OutlinedButton.icon(
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: Text(
                                              isQuiz
                                                  ? 'Quiz Result'
                                                  : 'Submitted Code',
                                              style: GoogleFonts.outfit(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            content: SingleChildScrollView(
                                              child: Container(
                                                width: double.maxFinite,
                                                padding: const EdgeInsets.all(
                                                  16,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[100],
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: Colors.grey[300]!,
                                                  ),
                                                ),
                                                child: isQuiz
                                                    ? Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Text(
                                                            'Score: ${response['score']} / ${response['total_questions']}',
                                                            style:
                                                                GoogleFonts.outfit(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 18,
                                                                ),
                                                          ),
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          Text(
                                                            'Submitted at: ${_formatDate(response['submitted_at'] ?? '')}',
                                                            style:
                                                                GoogleFonts.outfit(
                                                                  fontSize: 12,
                                                                  color: Colors
                                                                      .grey[600],
                                                                ),
                                                          ),
                                                        ],
                                                      )
                                                    : SelectableText(
                                                        response['code'] ??
                                                            'No code found',
                                                        style:
                                                            GoogleFonts.firaCode(
                                                              fontSize: 13,
                                                            ),
                                                      ),
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: const Text('Close'),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      icon: Icon(
                                        isQuiz ? Icons.fact_check : Icons.code,
                                        size: 16,
                                      ),
                                      label: Text(
                                        isQuiz
                                            ? 'View Quiz Result'
                                            : 'View Code',
                                        style: GoogleFonts.outfit(fontSize: 12),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _rejectApplication,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Reject'),
            ),
          ),
          const SizedBox(width: 12),
          if (_application!.status == 'applied')
            Expanded(
              child: FilledButton(
                onPressed: _shortlistApplication,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Shortlist'),
              ),
            ),
          if (_application!.status == 'shortlisted' ||
              _application!.status == 'in_progress') ...[
            Expanded(
              child: OutlinedButton(
                onPressed: _progressToNextRound,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Next Round'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _selectCandidate,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Select'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<dynamic> _parseList(dynamic data) {
    if (data == null) return [];
    if (data is List) return data;
    if (data is String) {
      if (data.isEmpty) return [];
      try {
        final decoded = jsonDecode(data);
        if (decoded is List) return decoded;
        return [decoded]; // treat as single item list
      } catch (_) {
        return [data]; // treat as single item list
      }
    }
    return [data]; // fallback
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, yyyy').format(date);
    } catch (_) {
      return '';
    }
  }

  void _playVideo(String url) {
    showDialog(
      context: context,
      builder: (context) => _VideoPlayerDialog(videoUrl: url),
    );
  }

  Future<void> _shortlistApplication() async {
    try {
      await ref
          .read(hiringPipelineProvider)
          .shortlistApplication(widget.applicationId);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Applicant shortlisted!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _rejectApplication() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Application?'),
        content: const Text(
          'Are you sure you want to reject this application?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref
            .read(hiringPipelineProvider)
            .rejectApplication(widget.applicationId);
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Application rejected')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Future<void> _progressToNextRound() async {
    try {
      await ref
          .read(hiringPipelineProvider)
          .progressToNextRound(widget.applicationId);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Moved to next round!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _selectCandidate() async {
    // Show offer dialog
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _SelectCandidateDialog(),
    );

    if (result != null) {
      try {
        await ref
            .read(hiringPipelineProvider)
            .selectCandidate(
              applicationId: widget.applicationId,
              offerType: result['offer_type'],
              packageAmount: result['package_amount'],
              joiningDate: result['joining_date'],
              location: result['location'],
            );
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Candidate selected and offer extended!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  Future<void> _evaluateSubmission(String submissionId, String decision) async {
    try {
      await ref
          .read(hiringPipelineProvider)
          .evaluateSubmission(submissionId: submissionId, decision: decision);

      print('Evaluation submitted, reloading data...');
      await _loadData();
      print('Data reloaded.');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Submission marked as ${decision.toUpperCase()}'),
            backgroundColor: decision == 'pass' ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}

class _SelectCandidateDialog extends StatefulWidget {
  @override
  State<_SelectCandidateDialog> createState() => _SelectCandidateDialogState();
}

class _SelectCandidateDialogState extends State<_SelectCandidateDialog> {
  final _packageController = TextEditingController();
  final _locationController = TextEditingController();
  String _offerType = 'full_time';
  DateTime? _joiningDate;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Extend Offer',
        style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _offerType,
              decoration: InputDecoration(
                labelText: 'Offer Type',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'full_time', child: Text('Full Time')),
                DropdownMenuItem(
                  value: 'internship',
                  child: Text('Internship'),
                ),
                DropdownMenuItem(value: 'ppo', child: Text('PPO')),
                DropdownMenuItem(value: 'contract', child: Text('Contract')),
              ],
              onChanged: (v) => setState(() => _offerType = v!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _packageController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Package (LPA)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _locationController,
              decoration: InputDecoration(
                labelText: 'Location',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text(
                _joiningDate == null
                    ? 'Select Joining Date'
                    : DateFormat.yMMMd().format(_joiningDate!),
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 30)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() => _joiningDate = date);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context, {
              'offer_type': _offerType,
              'package_amount': double.tryParse(_packageController.text),
              'location': _locationController.text.isNotEmpty
                  ? _locationController.text
                  : null,
              'joining_date': _joiningDate,
            });
          },
          child: const Text('Extend Offer'),
        ),
      ],
    );
  }
}

class _VideoPlayerDialog extends StatefulWidget {
  final String videoUrl;

  const _VideoPlayerDialog({super.key, required this.videoUrl});

  @override
  State<_VideoPlayerDialog> createState() => _VideoPlayerDialogState();
}

class _VideoPlayerDialogState extends State<_VideoPlayerDialog> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );
      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: true,
        looping: false,
        aspectRatio: _videoPlayerController.value.aspectRatio,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                errorMessage,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
        },
      );
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Error initializing video player: $e');
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
        child: AspectRatio(
          aspectRatio: _videoPlayerController.value.isInitialized
              ? _videoPlayerController.value.aspectRatio
              : 16 / 9,
          child: Stack(
            children: [
              if (_chewieController != null &&
                  _chewieController!.videoPlayerController.value.isInitialized)
                Chewie(controller: _chewieController!)
              else
                const Center(child: CircularProgressIndicator()),

              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
