import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../data/learning_repository.dart';
import '../domain/learning_course.dart';
import '../domain/assessment.dart';
import 'widgets/learning_widgets.dart';
import 'widgets/learning_content_widgets.dart';

// Provider for course details
final courseDetailProvider = FutureProvider.family<LearningCourse, String>((
  ref,
  courseId,
) async {
  return ref
      .read(learningRepositoryProvider)
      .getCourseWithFullMetadata(courseId);
});

class LearningModuleScreen extends ConsumerStatefulWidget {
  final String courseId;
  final String sectionId;
  final CourseSection section;
  final String? initialLectureId;

  const LearningModuleScreen({
    super.key,
    required this.courseId,
    required this.sectionId,
    required this.section,
    this.initialLectureId,
  });

  @override
  ConsumerState<LearningModuleScreen> createState() =>
      _LearningModuleScreenState();
}

class _LearningModuleScreenState extends ConsumerState<LearningModuleScreen> {
  int _currentLectureIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialLectureId != null) {
      final index = widget.section.lectures.indexWhere(
        (l) => l.id == widget.initialLectureId,
      );
      if (index != -1) {
        _currentLectureIndex = index;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lecturesProgress = ref.watch(
      lectureProgressProvider(widget.courseId),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.section.title,
          style: GoogleFonts.outfit(
            color: AppTheme.textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.bookmark_border), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          _buildProgressBar(),

          Expanded(
            child: lecturesProgress.when(
              data: (progress) => _buildContent(progress),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error: $e')),
            ),
          ),

          // Bottom navigation
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    if (widget.section.lectures.isEmpty) return const SizedBox.shrink();

    final progress =
        (_currentLectureIndex + 1) / widget.section.lectures.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lecture ${_currentLectureIndex + 1} of ${widget.section.lectures.length}',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}% Complete',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppTheme.primaryColor,
            ),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<LectureProgress> progressList) {
    if (widget.section.lectures.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 80,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'No content available',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    final currentLecture = widget.section.lectures[_currentLectureIndex];
    final isCompleted = progressList.any(
      (p) => p.lectureId == currentLecture.id && p.completed,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lecture title
          Text(
            currentLecture.title,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              _buildLectureTypeBadge(currentLecture.type),
              const SizedBox(width: 8),
              Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text(
                '${currentLecture.durationMinutes} min',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
              const Spacer(),
              if (isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 14,
                        color: Colors.green.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Completed',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 24),

          if (currentLecture.description != null &&
              currentLecture.description!.isNotEmpty) ...[
            Text(
              currentLecture.description!,
              style: GoogleFonts.outfit(
                fontSize: 15,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Content based on type
          _buildLectureContent(currentLecture),

          const SizedBox(height: 32),

          // Mark as complete button
          if (!isCompleted)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _markAsComplete(currentLecture.id),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Mark as Complete'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Lecture list
          Text(
            'Module Content',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...widget.section.lectures.asMap().entries.map((entry) {
            final index = entry.key;
            final lecture = entry.value;
            final lectureCompleted = progressList.any(
              (p) => p.lectureId == lecture.id && p.completed,
            );

            return _buildLectureListItem(
              lecture,
              index,
              lectureCompleted,
              index == _currentLectureIndex,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLectureTypeBadge(String type) {
    Color color;
    IconData icon;
    String label;

    switch (type.toLowerCase()) {
      case 'video':
        color = const Color(0xFFEF4444);
        icon = Icons.play_circle_outline;
        label = 'Video';
        break;
      case 'pdf':
      case 'article':
        color = const Color(0xFF8B5CF6);
        icon = Icons.description_outlined;
        label = 'Reading';
        break;
      case 'assignment':
      case 'quiz':
        color = const Color(0xFF10B981);
        icon = Icons.assignment_outlined;
        label = 'Assessment';
        break;
      default:
        color = Colors.grey;
        icon = Icons.circle;
        label = type;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLectureContent(CourseLecture lecture) {
    // If no URL, show empty message
    if (lecture.contentUrl.isEmpty && lecture.type != 'quiz') {
      // Quiz doesn't need URL necessarily
      return Center(child: Text('No content URL provided.'));
    }

    switch (lecture.type.toLowerCase()) {
      case 'video':
        if (lecture.contentUrl.contains('youtube') ||
            lecture.contentUrl.contains('youtu.be')) {
          return CustomYouTubePlayer(
            videoUrl: lecture.contentUrl,
            onVideoCompleted: () => _markAsComplete(lecture.id),
          );
        } else {
          return CustomVideoPlayer(
            videoUrl: lecture.contentUrl,
            onVideoCompleted: () => _markAsComplete(lecture.id),
          );
        }
      case 'pdf':
      case 'article':
        return CustomPDFViewer(
          pdfUrl: lecture.contentUrl,
          onDocumentRead: () => _markAsComplete(lecture.id),
        );
      default:
        if (lecture.contentUrl.isNotEmpty) {
          return _buildExternalLinkCard(lecture.contentUrl);
        }
        return const SizedBox.shrink();
    }
  }

  Widget _buildExternalLinkCard(String url) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withOpacity(0.1),
            AppTheme.secondaryColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.link,
              color: AppTheme.primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'External Resource',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  url,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: () {
              // Open link
            },
            icon: const Icon(Icons.open_in_new),
            color: AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildLectureListItem(
    CourseLecture lecture,
    int index,
    bool isCompleted,
    bool isCurrent,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isCurrent
            ? AppTheme.primaryColor.withOpacity(0.05)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent ? AppTheme.primaryColor : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isCompleted
                ? Colors.green.shade50
                : AppTheme.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isCompleted
                ? Icon(Icons.check, color: Colors.green.shade700, size: 18)
                : Text(
                    '${index + 1}',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
          ),
        ),
        title: Text(
          lecture.title,
          style: GoogleFonts.outfit(
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          '${lecture.durationMinutes} min',
          style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey.shade600),
        ),
        trailing: isCurrent
            ? const Icon(Icons.play_arrow, color: AppTheme.primaryColor)
            : null,
        onTap: () {
          setState(() => _currentLectureIndex = index);
        },
      ),
    );
  }

  Widget _buildBottomNav() {
    final isFirstLecture = _currentLectureIndex == 0;
    final isLastLecture =
        _currentLectureIndex == widget.section.lectures.length - 1;

    return Container(
      padding: const EdgeInsets.all(24),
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
          if (!isFirstLecture)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _currentLectureIndex--),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Previous'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          if (!isFirstLecture && !isLastLecture) const SizedBox(width: 16),
          if (!isLastLecture)
            Expanded(
              child: FilledButton.icon(
                onPressed: () => setState(() => _currentLectureIndex++),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Next'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          if (isLastLecture)
            Expanded(
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Finish Module'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _markAsComplete(String lectureId) async {
    await ref.read(learningRepositoryProvider).markLectureComplete(lectureId);
    ref.invalidate(lectureProgressProvider(widget.courseId));
  }
}

// Provider for lecture progress
final lectureProgressProvider =
    FutureProvider.family<List<LectureProgress>, String>((ref, courseId) async {
      return ref.read(learningRepositoryProvider).getLectureProgress(courseId);
    });
