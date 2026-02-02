import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/theme/app_theme.dart';
import '../../../student/data/learning_repository.dart';
import '../../../student/domain/learning_course.dart';
import '../providers/landing_stats_provider.dart';

class PlatformAnalyticsBoard extends ConsumerWidget {
  const PlatformAnalyticsBoard({super.key});

  void _showLoginRequired(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Join the Community',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Log in or Sign up to interact with posts, view full profiles, and access exclusive placement opportunities.',
          style: GoogleFonts.outfit(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Login Now'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(landingStatsProvider);
    final feedAsync = ref.watch(landingFeedProvider);
    final coursesAsync = ref.watch(allCoursesProvider);

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 900;

    return LayoutBuilder(
      builder: (context, boxConstraints) {
        // Enforce scrolling behavior regardless of parent constraints
        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : (isTablet ? 32 : 48)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Header
              Text(
                'ElevateHire - Platform Insights',
                style: GoogleFonts.outfit(
                  fontSize: isMobile ? 24 : 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2, end: 0),

              Text(
                'Real-time growth & engagement metrics',
                style: GoogleFonts.outfit(
                  fontSize: isMobile ? 14 : 16,
                  color: Colors.black54,
                ),
              ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2, end: 0),

              SizedBox(height: isMobile ? 24 : 48),

              // Stats Grid
              statsAsync.when(
                data: (stats) => isMobile
                    ? Column(
                        children: [
                          _buildStatCard(
                            context,
                            'Active Students',
                            '${stats['total_students']}+',
                            Icons.people_alt_rounded,
                            Colors.blueAccent,
                            0,
                          ),
                          const SizedBox(height: 16),
                          _buildStatCard(
                            context,
                            'Partner Colleges',
                            '${stats['total_colleges']}+',
                            Icons.school_rounded,
                            Colors.orangeAccent,
                            100,
                          ),
                          const SizedBox(height: 16),
                          _buildStatCard(
                            context,
                            'Recruiters',
                            '${stats['total_recruiters']}+',
                            Icons.business_center_rounded,
                            Colors.greenAccent,
                            200,
                          ),
                          const SizedBox(height: 16),
                          _buildStatCard(
                            context,
                            'Placements',
                            '${stats['total_placements']}+',
                            Icons.verified_rounded,
                            Colors.purpleAccent,
                            300,
                          ),
                        ],
                      )
                    : Wrap(
                        spacing: 24,
                        runSpacing: 24,
                        children: [
                          _buildStatCard(
                            context,
                            'Active Students',
                            '${stats['total_students']}+',
                            Icons.people_alt_rounded,
                            Colors.blueAccent,
                            0,
                          ),
                          _buildStatCard(
                            context,
                            'Partner Colleges',
                            '${stats['total_colleges']}+',
                            Icons.school_rounded,
                            Colors.orangeAccent,
                            100,
                          ),
                          _buildStatCard(
                            context,
                            'Recruiters',
                            '${stats['total_recruiters']}+',
                            Icons.business_center_rounded,
                            Colors.greenAccent,
                            200,
                          ),
                          _buildStatCard(
                            context,
                            'Placements',
                            '${stats['total_placements']}+',
                            Icons.verified_rounded,
                            Colors.purpleAccent,
                            300,
                          ),
                        ],
                      ),
                loading: () => const SizedBox(
                  height: 100,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => const SizedBox.shrink(),
              ),

              SizedBox(height: isMobile ? 32 : 48),

              // Available Courses Section
              Text(
                'Available Courses',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 16),
              _buildCoursesSection(context, coursesAsync),

              SizedBox(height: isMobile ? 32 : 48),

              // Campus Updates Feed
              Text(
                'Campus Updates',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ).animate().fadeIn(delay: 500.ms),

              const SizedBox(height: 16),

              _buildFeedContent(feedAsync, constraints: boxConstraints),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCoursesSection(
    BuildContext context,
    AsyncValue<List<LearningCourse>> coursesAsync,
  ) {
    return coursesAsync.when(
      data: (courses) {
        if (courses.isEmpty) {
          return const Text('No courses available yet.');
        }

        final screenWidth = MediaQuery.of(context).size.width;

        // Responsive Grid Logic
        int crossAxisCount;
        if (screenWidth > 1200) {
          crossAxisCount = 4;
        } else if (screenWidth > 800) {
          crossAxisCount = 3;
        } else if (screenWidth > 600) {
          crossAxisCount = 2;
        } else {
          crossAxisCount = 1;
        }

        // Limit to 8 courses max for the dashboard view
        final displayCourses = courses.take(8).toList();

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.8, // Taller cards to prevent overflow
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: displayCourses.length,
          itemBuilder: (context, index) {
            final course = displayCourses[index];
            return _buildCourseCard(context, course, index * 100);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Text('Detailed Error: $err'),
    );
  }

  Widget _buildCourseCard(
    BuildContext context,
    LearningCourse course,
    int delayMs,
  ) {
    // Generate a consistent color based on the course title length
    final List<Color> cardColors = [
      const Color(0xFF6C63FF), // Purple
      const Color(0xFFFF6584), // Pink
      const Color(0xFF3B82F6), // Blue
      const Color(0xFF10B981), // Emerald
      const Color(0xFFF59E0B), // Amber
      const Color(0xFF8B5CF6), // Violet
      const Color(0xFFEC4899), // Rose
      const Color(0xFF0EA5E9), // Sky
    ];
    final colorIndex = course.title.length % cardColors.length;
    final themeColor = cardColors[colorIndex];

    return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: themeColor.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail / Placeholder
              Expanded(
                flex: 3,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (course.thumbnailAsset.isNotEmpty)
                        Image.network(
                          course.thumbnailAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  themeColor.withOpacity(0.8),
                                  themeColor,
                                ],
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.school_rounded,
                                size: 48,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [themeColor.withOpacity(0.8), themeColor],
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                right: -20,
                                bottom: -20,
                                child: Icon(
                                  Icons.school_rounded,
                                  size: 120,
                                  color: Colors.white.withOpacity(0.1),
                                ),
                              ),
                              Center(
                                child: Icon(
                                  Icons.auto_stories_rounded,
                                  size: 48,
                                  color: Colors.white.withOpacity(0.95),
                                ),
                              ),
                            ],
                          ),
                        ),
                      // "Popular" or Tag badge
                      if (colorIndex % 3 == 0)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            child: Text(
                              'FEATURED',
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Content
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: themeColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              course.category.toUpperCase(),
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: themeColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            course.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              height: 1.2,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_filled_rounded,
                            size: 16,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${course.estimatedDurationWeeks ?? 4} Weeks',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delayMs))
        .slideY(begin: 0.1, end: 0);
  }

  Widget _buildFeedContent(
    AsyncValue<List<Map<String, dynamic>>> feedAsync, {
    required BoxConstraints constraints,
  }) {
    // Determine grid vs list based on available width
    final bool useGrid = constraints.maxWidth > 500;

    Widget content = feedAsync.when(
      data: (posts) {
        final displayPosts = posts.take(6).toList();

        if (displayPosts.isEmpty) {
          return Center(
            child: Text(
              'No updates yet.',
              style: GoogleFonts.outfit(color: Colors.grey),
            ),
          );
        }

        if (useGrid) {
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.85,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
            ),
            itemCount: displayPosts.length,
            itemBuilder: (context, index) =>
                _buildPostItem(context, displayPosts[index], index),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: displayPosts.length,
          itemBuilder: (context, index) =>
              _buildPostItem(context, displayPosts[index], index),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text(
        'Failed to load feed',
        style: GoogleFonts.outfit(color: Colors.grey),
      ),
    );

    return content;
  }

  Widget _buildPostItem(
    BuildContext context,
    Map<String, dynamic> post,
    int index,
  ) {
    String? imageUrl;
    if (post['image_urls'] != null) {
      try {
        final images = post['image_urls'];
        if (images is List && images.isNotEmpty) {
          imageUrl = images[0] as String?;
        }
      } catch (_) {}
    }
    return _buildActivityItem(
      context,
      post['content'] ?? '',
      post['created_at'] ?? DateTime.now().toIso8601String(),
      post['author_role'] ?? 'student',
      post['author_name'] ?? 'User',
      imageUrl,
      post,
      index * 100,
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
    int delayMs,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Container(
      width: isMobile ? double.infinity : 180,
      padding: EdgeInsets.all(isMobile ? 24 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(isMobile ? 20 : 16),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color.withOpacity(0.2), color.withOpacity(0.1)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: isMobile ? 32 : 28),
          ),
          SizedBox(width: isMobile ? 16 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontSize: isMobile ? 32 : 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: isMobile ? 14 : 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delayMs)).scale();
  }

  Widget _buildActivityItem(
    BuildContext context,
    String title,
    String timeStr,
    String role,
    String author,
    String? imageUrl,
    Map<String, dynamic> postData, // Pass full post data for extra fields
    int delayMs,
  ) {
    // 1. Identity Logic
    final r = role.toLowerCase();

    // Robust Check: SQL boolean OR Client-side Role check
    final bool isCollegePost =
        (postData['is_college_post'] == true) ||
        (r == 'admin' || r == 'college_admin');

    String orgName = postData['org_name'] ?? '';
    // Fix for user request: Override default/empty with correct institute
    if (orgName == 'ElevateHire Academy' || orgName.isEmpty) {
      orgName = 'Poornaprajna Institute of Managment';
    }

    final String? orgLogo = postData['org_logo'];

    String displayName = author;
    String? displayAvatarUrl = postData['author_avatar'];

    // Subtitle Component
    Widget subtitleWidget;

    IconData fallbackIcon = Icons.person;
    Color badgeColor = AppTheme.primaryColor;
    bool isVerified = false;

    if (isCollegePost) {
      // College Admin Post
      displayName = orgName.isNotEmpty ? orgName : author;
      displayAvatarUrl = orgLogo;

      subtitleWidget = Text(
        'Official Update',
        style: GoogleFonts.outfit(fontSize: 11, color: Colors.black54),
      );

      fallbackIcon = Icons.school_rounded;
      badgeColor = Colors.orange;
      isVerified = true;
    } else if (r == 'recruiter') {
      // Recruiter Post
      subtitleWidget = Text(
        orgName.isNotEmpty ? 'Recruiter at $orgName' : 'Recruiter',
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.outfit(fontSize: 11, color: Colors.black54),
      );

      fallbackIcon = Icons.business_center_rounded;
      badgeColor = Colors.green;
      isVerified = true;
    } else {
      // Student Post
      // Format: [College Logo/Icon] student at [College Name]
      subtitleWidget = Row(
        children: [
          if (orgName.isNotEmpty) ...[
            Container(
              width: 14,
              height: 14,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.orange.withValues(alpha: 0.1),
                image: orgLogo != null && orgLogo.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(orgLogo),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: (orgLogo == null || orgLogo.isEmpty)
                  ? const Icon(Icons.school, size: 8, color: Colors.orange)
                  : null,
            ),
            Flexible(
              child: Text(
                'student at $orgName',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(fontSize: 11, color: Colors.black54),
              ),
            ),
          ] else
            Text(
              'Student',
              style: GoogleFonts.outfit(fontSize: 11, color: Colors.black54),
            ),
        ],
      );
    }

    return InkWell(
          onTap: () => _showLoginRequired(context),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER: Avatar + Name/Subtitle
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: badgeColor.withValues(alpha: 0.1),
                      backgroundImage:
                          displayAvatarUrl != null &&
                              displayAvatarUrl.isNotEmpty
                          ? NetworkImage(displayAvatarUrl)
                          : null,
                      child:
                          (displayAvatarUrl == null || displayAvatarUrl.isEmpty)
                          ? Icon(fallbackIcon, color: badgeColor, size: 20)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  displayName,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              if (isVerified)
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Icon(
                                    Icons.verified,
                                    size: 14,
                                    color: Colors.blue,
                                  ),
                                ),
                            ],
                          ),
                          // Subtitle Row
                          subtitleWidget,
                        ],
                      ),
                    ),
                    Text(
                      timeago.format(
                        DateTime.parse(timeStr),
                        locale: 'en_short',
                      ),
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // BODY TEXT
                Text(
                  title,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),

                // LARGE IMAGE (If present)
                if (imageUrl != null)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: double.infinity,
                    child: AspectRatio(
                      aspectRatio: 4 / 3, // Squarish aspect ratio
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(imageUrl, fit: BoxFit.cover),
                      ),
                    ),
                  ),

                // FOOTER (Optional Mock Actions for "Real" feel)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.thumb_up_alt_outlined,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Like',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Icon(
                        Icons.comment_outlined,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Comment',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delayMs))
        .slideY(begin: 0.2, end: 0);
  }
}
