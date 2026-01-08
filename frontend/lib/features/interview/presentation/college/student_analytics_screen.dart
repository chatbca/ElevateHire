import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/interview_models.dart';
import '../interview_providers.dart';
import 'faculty_review_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class StudentAnalyticsScreen extends ConsumerStatefulWidget {
  const StudentAnalyticsScreen({super.key});

  @override
  ConsumerState<StudentAnalyticsScreen> createState() =>
      _StudentAnalyticsScreenState();
}

class _StudentAnalyticsScreenState
    extends ConsumerState<StudentAnalyticsScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Student Analytics',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          elevation: 0,
          bottom: const TabBar(
            tabs: [
              Tab(text: "Mock Submissions"),
              Tab(text: "Practice Logs"),
            ],
          ),
        ),
        body: Consumer(
          builder: (context, ref, _) {
            final repo = ref.watch(interviewRepositoryProvider);

            return FutureBuilder<List<InterviewAttempt>>(
              future: repo.getAllInterviews(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                final allAttempts = snapshot.data ?? [];

                // FILTER:
                // Mocks = mockAttemptId is NOT null
                // Practice = mockAttemptId IS null
                final mocks = allAttempts
                    .where((a) => a.mockAttemptId != null)
                    .toList();
                final practice = allAttempts
                    .where((a) => a.mockAttemptId == null)
                    .toList();

                return TabBarView(
                  children: [
                    _buildMockDashboard(mocks, ref),
                    _buildPracticeList(practice),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildMockDashboard(List<InterviewAttempt> attempts, WidgetRef ref) {
    if (attempts.isEmpty)
      return const Center(child: Text("No mock submissions."));

    // GROUP BY MOCK ID
    final Map<String, List<InterviewAttempt>> grouped = {};
    for (var a in attempts) {
      final key = a.mockAttemptId ?? 'unknown';
      grouped.putIfAbsent(key, () => []).add(a);
    }

    final List<Widget> cards = [];
    double totalMockAvg = 0;
    int gradedMocksCount = 0;

    grouped.forEach((mockId, groupAttempts) {
      if (groupAttempts.isEmpty) return;

      // Group Metrics
      double groupTotalScore = 0;
      int groupGradedCount = 0;

      final studentName = groupAttempts.first.studentName ?? "Unknown Student";
      final date = groupAttempts.first.createdAt;
      final mockTitle = groupAttempts.first.mockTitle ?? "Mock Exam";

      for (var a in groupAttempts) {
        if (a.facultyScore != null) {
          groupTotalScore += a.facultyScore!;
          groupGradedCount++;
        }
      }

      final groupAvg = groupGradedCount > 0
          ? (groupTotalScore / groupGradedCount)
          : 0.0;
      // Use mockTotalScore if available, otherwise fallback to individual scores
      if (groupAttempts.first.mockTotalScore != null) {
        totalMockAvg += groupAttempts.first.mockTotalScore!;
        gradedMocksCount++;
      } else if (groupGradedCount > 0) {
        totalMockAvg += groupAvg;
        gradedMocksCount++;
      }

      final isEvaluated = groupGradedCount > 0; // Simplified
      final pendingCount = groupAttempts
          .where((a) => a.facultyScore == null)
          .length;

      cards.add(
        Card(
          elevation: 0,
          color: Colors.purple.shade50,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              radius: 20,
              child: Text(
                studentName.isNotEmpty
                    ? studentName.substring(0, 1).toUpperCase()
                    : "S",
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              studentName,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Text(
              "Submitted: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(date)}",
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    groupAttempts.first.mockTotalScore != null
                        ? "${groupAttempts.first.mockTotalScore}/100"
                        : (isEvaluated
                              ? "${(groupAvg * groupGradedCount).toStringAsFixed(0)}*" // Provisional
                              : "Pending"),
                    style: GoogleFonts.poppins(
                      color:
                          groupAttempts.first.mockTotalScore != null ||
                              isEvaluated
                          ? Colors.green.shade800
                          : Colors.orange.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: Colors.green,
                  ),
                ],
              ),
            ),
            onTap: () {
              _showMockDetails(context, ref, studentName, groupAttempts);
            },
          ),
        ),
      );
    });

    final overallAvg = gradedMocksCount > 0
        ? (totalMockAvg / gradedMocksCount).toStringAsFixed(1)
        : "0.0";

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // DASHBOARD
        Text(
          "Overview",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: "Mock Sessions",
                value: "${grouped.length}",
                icon: Icons.assignment,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                title: "Avg Grade",
                value: overallAvg,
                icon: Icons.grading,
                color: Colors.green,
              ),
            ),
          ],
        ),

        // Removed Top Performer for cleanliness or implement later based on Groups
        const SizedBox(height: 24),
        Text(
          "Submissions Queue",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        ...cards,
      ],
    );
  }

  void _showMockDetails(
    BuildContext context,
    WidgetRef ref,
    String studentName,
    List<InterviewAttempt> attempts,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollController) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "$studentName's Mock Exam",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: attempts.length,
                    itemBuilder: (ctx, index) {
                      final attempt = attempts[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(
                            attempt.question?.questionText ?? "Question",
                          ),
                          subtitle: Text(attempt.status),
                          trailing: Text(
                            attempt.facultyScore != null
                                ? "${attempt.facultyScore}"
                                : "Pending",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: attempt.facultyScore != null
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPracticeList(List<InterviewAttempt> attempts) {
    if (attempts.isEmpty)
      return const Center(child: Text("No practice sessions found."));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: attempts.length,
      itemBuilder: (context, index) {
        final attempt = attempts[index];
        final score = attempt.scoreJson['total'] ?? 0;

        return Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.purple,
              child: Icon(Icons.psychology, color: Colors.white),
            ),
            title: Text(
              attempt.studentName ?? "Student",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              "Practiced: ${attempt.question?.questionText ?? 'Question'}",
            ),
            trailing: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "$score/10",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                    ),
                  ),
                  const Text("AI Score", style: TextStyle(fontSize: 8)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopPerformerCard extends StatelessWidget {
  final String name;
  final String score;
  const _TopPerformerCard({required this.name, required this.score});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade800, Colors.blue.shade600],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(Icons.emoji_events, color: Colors.orange),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Top Performer",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  name,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                score,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "Score",
                style: TextStyle(color: Colors.white70, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
