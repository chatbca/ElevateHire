import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'interview_providers.dart';
import '../domain/interview_models.dart';
// import 'college/faculty_review_screen.dart'; // Not used currently

class StudentDashboardAnalytics extends ConsumerStatefulWidget {
  const StudentDashboardAnalytics({super.key});

  @override
  ConsumerState<StudentDashboardAnalytics> createState() =>
      _StudentDashboardAnalyticsState();
}

class _StudentDashboardAnalyticsState
    extends ConsumerState<StudentDashboardAnalytics> {
  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(interviewRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "My Interview Analytics",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<InterviewAttempt>>(
        future: repo.getHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final attempts = snapshot.data ?? [];
          if (attempts.isEmpty) {
            return const Center(child: Text("No interview history yet."));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSummaryCards(attempts),
                const SizedBox(height: 24),
                Text(
                  "Recent Performance",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: attempts.length,
                  itemBuilder: (context, index) {
                    final attempt = attempts[index];
                    return _buildAttemptCard(context, attempt);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(List<InterviewAttempt> attempts) {
    // Calculate Average Score
    double totalScore = 0;
    int reviewedCount = 0;

    for (var a in attempts) {
      if (a.facultyScore != null) {
        totalScore += a.facultyScore!;
        reviewedCount++;
      } else {
        // Fallback to AI score total if available
        var aiScore = a.scoreJson['total'];
        if (aiScore is int) {
          totalScore += aiScore;
          reviewedCount++;
        }
      }
    }

    final avgScore = reviewedCount > 0
        ? (totalScore / reviewedCount).toStringAsFixed(1)
        : "0.0";

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: "Avg Skill Score",
            value: "$avgScore / 10",
            color: Colors.blueAccent,
            icon: Icons.bar_chart,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatCard(
            title: "Interviews",
            value: "${attempts.length}",
            color: Colors.orangeAccent,
            icon: Icons.video_camera_front,
          ),
        ),
      ],
    );
  }

  Widget _buildAttemptCard(BuildContext context, InterviewAttempt attempt) {
    final dateStr = DateFormat('MMM d, yyyy').format(attempt.createdAt);
    final score = attempt.facultyScore ?? attempt.scoreJson['total'] ?? '-';

    // Determine status color
    Color statusColor = Colors.grey;
    if (attempt.status == 'Evaluated') statusColor = Colors.blue;
    if (attempt.status == 'Reviewed') statusColor = Colors.green;
    if (attempt.status == 'Pending Review') statusColor = Colors.orange;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.1),
          child: Icon(Icons.videocam, color: statusColor),
        ),
        title: Text(
          attempt.question?.questionText ?? "Interview Question",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              dateStr,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    attempt.status,
                    style: TextStyle(
                      fontSize: 10,
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "$score",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const Text("Score", style: TextStyle(fontSize: 10)),
          ],
        ),
        // Navigate to details if needed? For now just static.
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
