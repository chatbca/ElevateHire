import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../domain/interview_models.dart';
import 'interview_providers.dart';
import 'college/college_interview_dashboard.dart';
import 'student_reviews_screen.dart';
import 'student_dashboard_analytics.dart';

class InterviewLandingScreen extends ConsumerWidget {
  const InterviewLandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Interview Prep',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: "College Admin",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CollegeInterviewDashboard(),
                ),
              );
            },
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHero(context),
            const SizedBox(height: 20),
            // Real Stats Section
            _buildStatsOverview(ref),
            const SizedBox(height: 20),
            Text(
              'Quick Start',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildQuickAccessGrid(context),
            const SizedBox(height: 20),
            Text(
              'Recent Activity',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildRecentActivity(ref),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade800, Colors.blue.shade500],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Practice makes Perfect',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Master your interview skills with video practice and instant feedback.',
                  style: GoogleFonts.poppins(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Navigate to Question Bank for 'HR' category as default start
                    // Or open category selector
                    // For now, simple navigation
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue.shade800,
                  ),
                  child: const Text('Start Recording Now'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Icon or Image
          Icon(
            Icons.video_camera_front_rounded,
            size: 80,
            color: Colors.white.withOpacity(0.2),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildActionCard(
          context,
          'Learning Hub',
          'Videos & Guides',
          Icons.school_rounded,
          Colors.orange.shade100,
          Colors.orange.shade800,
          () => Navigator.pushNamed(context, '/interview-learning'),
        ),
        _buildActionCard(
          context,
          'Practice Questions',
          'HR & Technical',
          Icons.question_answer_rounded,
          Colors.purple.shade100,
          Colors.purple.shade800,
          () => Navigator.pushNamed(context, '/interview-question'),
        ),
        _buildActionCard(
          context,
          'Mock Interviews',
          'Full simulations',
          Icons.timer_rounded,
          Colors.green.shade100,
          Colors.green.shade800,
          () {}, // TODO: Mock Interview
        ),
        _buildActionCard(
          context,
          'My Reviews',
          'Feedback & Scores',
          Icons.rate_review_rounded,
          Colors.blue.shade100,
          Colors.blue.shade800,
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StudentReviewsScreen()),
          ),
        ),
        _buildActionCard(
          context,
          'Analytics',
          'Skill Analysis',
          Icons.bar_chart_rounded,
          Colors.teal.shade100,
          Colors.teal.shade800,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const StudentDashboardAnalytics(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsOverview(WidgetRef ref) {
    final historyAsync = ref.watch(interviewHistoryProvider);
    return historyAsync.when(
      data: (history) {
        if (history.isEmpty) return const SizedBox.shrink();

        // Calculation Engine
        final totalSessions = history.length;
        double totalScore = 0;
        int scoreCount = 0;
        for (var h in history) {
          if (h.scoreJson['total'] != null) {
            totalScore += (h.scoreJson['total'] as num).toDouble();
            scoreCount++;
          }
        }
        final avgScore = scoreCount > 0
            ? (totalScore / scoreCount).toStringAsFixed(1)
            : "0.0";
        final evaluatedCount = history
            .where((e) => e.status == 'Evaluated')
            .length;

        return Row(
          children: [
            Expanded(
              child: _statCard(
                'Sessions',
                '$totalSessions',
                Icons.videocam,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                'Avg Score',
                avgScore,
                Icons.analytics,
                Colors.purple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                'Reviewed',
                '$evaluatedCount',
                Icons.check_circle,
                Colors.green,
              ),
            ),
          ],
        );
      },
      loading: () => const LinearProgressIndicator(),
      error: (e, s) => const SizedBox.shrink(),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color bg,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: color.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(WidgetRef ref) {
    final historyAsync = ref.watch(interviewHistoryProvider);

    return historyAsync.when(
      data: (history) {
        if (history.isEmpty) {
          return Center(
            child: Text(
              'No practice sessions yet.',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: history.length > 5 ? 5 : history.length,
          itemBuilder: (context, index) {
            final attempt = history[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: attempt.status == 'Evaluated'
                      ? Colors.green.withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                  child: Icon(
                    Icons.video_file,
                    color: attempt.status == 'Evaluated'
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
                title: Text(
                  attempt.question?.questionText ?? 'Answer',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  'Score: ${attempt.scoreJson?['total'] ?? 'Pending'} • ${attempt.status}',
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/interview-result',
                    arguments: attempt,
                  );
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Text('Error: $e'),
    );
  }
}
