import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../data/learning_repository.dart';
import '../domain/learning_course.dart';

class LearningPathScreen extends ConsumerStatefulWidget {
  final LearningCourse course;

  const LearningPathScreen({super.key, required this.course});

  @override
  ConsumerState<LearningPathScreen> createState() => _LearningPathScreenState();
}

class _LearningPathScreenState extends ConsumerState<LearningPathScreen> {
  bool _isEnrolling = false;

  Future<void> _enroll() async {
    setState(() => _isEnrolling = true);
    try {
      await ref
          .read(learningRepositoryProvider)
          .enrollInCourse(widget.course.id);
      ref.refresh(myLearningProvider); // Refresh the list

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Path Started! Good luck on your journey.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isEnrolling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;

    // Check if passed course object says it's enrolled (e.g. from My Learning tab)
    // OR if it exists in the fetched enrolled courses list.
    final isEnrolled =
        course.isEnrolled ||
        ref
            .watch(myLearningProvider)
            .when(
              data: (courses) => courses.any((c) => c.id == course.id),
              loading: () =>
                  false, // Don't show Enroll button while loading just in case? Or default to false?
              // If we are loading and course.isEnrolled is false, we might show Enroll button briefly.
              // Ideally rely on the provider data once loaded.
              error: (_, __) => false,
            );

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(course),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderInfo(course),
                  const SizedBox(height: 32),
                  _buildGuideSection(),
                  const SizedBox(height: 32),
                  Text(
                    'Your Roadmap',
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Follow the timeline to master the skills step-by-step.',
                    style: GoogleFonts.outfit(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),
                  _buildTimeline(course, isEnrolled),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: !isEnrolled ? _buildEnrollButton() : null,
    );
  }

  Widget _buildSliverAppBar(LearningCourse course) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 200,
      leading: const BackButton(color: Colors.white),
      backgroundColor: AppTheme.primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(
                  (course.title.hashCode * 0xFFFFFF).toInt(),
                ).withOpacity(0.9),
                Color(
                  ((course.title.hashCode + 1) * 0xFFFFFF).toInt(),
                ).withOpacity(0.7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                bottom: -20,
                child: Icon(
                  Icons.map_outlined,
                  size: 150,
                  color: Colors.white.withOpacity(0.15),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'CAREER PATH',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        course.title,
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderInfo(LearningCourse course) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          course.description,
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: Colors.grey[700],
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStat(
              Icons.calendar_today,
              '${course.sections.length} Weeks',
              'Duration',
            ),
            _buildStat(Icons.work_outline, 'High', 'Relevance'),
            _buildStat(Icons.bar_chart, course.difficulty, 'Level'),
          ],
        ),
      ],
    );
  }

  Widget _buildStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text(
          label,
          style: GoogleFonts.outfit(color: Colors.grey, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildGuideSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundImage: NetworkImage(
              'https://i.pravatar.cc/150?img=12',
            ), // Mock guide
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assigned Guide',
                  style: GoogleFonts.outfit(fontSize: 12, color: Colors.blue),
                ),
                Text(
                  'Prof. Sarah Johnson',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.chat_bubble_outline, color: Colors.blue),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(LearningCourse course, bool isEnrolled) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: course.sections.length,
      itemBuilder: (context, index) {
        final section = course.sections[index];
        // Simple mock availability logic:
        // If not enrolled: All locked except 1st preview
        // If enrolled: Unlocked if previous is done (For now, all unlocked for demo)
        final isLocked = !isEnrolled && index > 0;
        final isCompleted = false; // To be connected to progress

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline Line
              Column(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Colors.green
                          : (isLocked
                                ? Colors.grey[300]
                                : AppTheme.primaryColor),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 4),
                      ],
                    ),
                    child: Icon(
                      isCompleted
                          ? Icons.check
                          : (isLocked ? Icons.lock : Icons.play_arrow),
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  if (index < course.sections.length - 1)
                    Expanded(
                      child: Container(width: 2, color: Colors.grey[200]),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              // Content
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[200]!),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WEEK ${index + 1}',
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isLocked ? Colors.grey : AppTheme.primaryColor,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        section.title,
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isLocked ? Colors.grey : Colors.black87,
                        ),
                      ),
                      if (!isLocked) ...[
                        const SizedBox(height: 12),
                        Column(
                          children: section.lectures
                              .map(
                                (lecture) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  leading: Icon(
                                    lecture.type == 'video'
                                        ? Icons.play_circle_outline
                                        : Icons.description_outlined,
                                    size: 20,
                                    color: Colors.grey[600],
                                  ),
                                  title: Text(
                                    lecture.title,
                                    style: GoogleFonts.poppins(fontSize: 13),
                                  ),
                                  trailing: Text(
                                    '${lecture.durationMinutes} min',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  onTap: () {
                                    // Navigate to player
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ],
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

  Widget _buildEnrollButton() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: FilledButton(
        onPressed: _isEnrolling ? null : _enroll,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: AppTheme.primaryColor,
        ),
        child: _isEnrolling
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white),
              )
            : Text(
                'Start This Path',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
