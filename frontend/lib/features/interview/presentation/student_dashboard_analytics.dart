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
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF10B981), Color(0xFF059669)],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 12 : 20,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: Text(
                            'My Interview Analytics',
                            style: GoogleFonts.poppins(
                              fontSize: isSmallScreen ? 18 : 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Flexible(
                      child: TabBar(
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white70,
                        labelStyle: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 14),
                        indicatorColor: Colors.white,
                        indicatorWeight: 3,
                        tabs: const [
                          Tab(text: "Mock Exams"),
                          Tab(text: "Practice Sessions"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                _buildAnalyticsView(mocks, isMock: true),
                _buildAnalyticsView(practice, isMock: false),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAnalyticsView(
    List<InterviewAttempt> attempts, {
    required bool isMock,
  }) {
    if (attempts.isEmpty) {
      return Center(
        child: Text("No ${isMock ? 'Mock Exams' : 'Practice Sessions'} found."),
      );
    }

    // GROUPING LOGIC FOR MOCKS
    if (isMock) {
      final Map<String, List<InterviewAttempt>> grouped = {};
      for (var a in attempts) {
        final key = a.mockAttemptId ?? 'unknown';
        grouped.putIfAbsent(key, () => []).add(a);
      }

      final List<Widget> cards = [];
      double totalMockAvg = 0;
      int gradedMocksCount = 0;

      grouped.forEach((mockId, groupAttempts) {
        // Calculate Group Metrics
        double groupTotalScore = 0;
        int groupGradedCount = 0;

        DateTime? date = groupAttempts.isNotEmpty
            ? groupAttempts.first.createdAt
            : null;

        // Check Status: If ANY are Pending, whole Mock is Pending? Or if ALL reviewed?
        // Let's say if ANY is 'Reviewed' we show score, or average of reviewed ones.

        for (var a in groupAttempts) {
          if (a.facultyScore != null) {
            groupTotalScore += a.facultyScore!;
            groupGradedCount++;
          }
        }

        final groupAvg = groupGradedCount > 0
            ? (groupTotalScore / groupGradedCount)
            : 0.0;

        if (groupGradedCount > 0) {
          totalMockAvg += groupAvg;
          gradedMocksCount++;
        }

        final isEvaluated = groupGradedCount > 0; // Simplified status
        // Or check if all are reviewed
        final allReviewed = groupAttempts.every(
          (a) => a.status == 'Reviewed' || a.status == 'Evaluated',
        );
        final mockTitle = groupAttempts.first.mockTitle ?? "Mock Exam";

        cards.add(
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.deepPurple,
                child: Icon(Icons.assignment, color: Colors.white),
              ),
              title: Text(
                mockTitle,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ), // TODO: Get Mock Title if possible
              subtitle: Text(
                "${date != null ? DateFormat('MMM d, yyyy').format(date) : ''} • ${groupAttempts.length} Questions",
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    groupAttempts.first.mockTotalScore != null
                        ? "${groupAttempts.first.mockTotalScore}/100"
                        : (isEvaluated
                              ? "${groupAvg.toStringAsFixed(1)}%"
                              : "Pending"),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color:
                          groupAttempts.first.mockTotalScore != null ||
                              isEvaluated
                          ? Colors.green
                          : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      });

      final overallAvg = gradedMocksCount > 0
          ? (totalMockAvg / gradedMocksCount).toStringAsFixed(1)
          : "0.0";

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: "Avg Mock Duration", // Placeholder or Avg Score
                    value: overallAvg,
                    color: Colors.purple,
                    icon: Icons.analytics,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _StatCard(
                    title: "Total Mocks",
                    value: "${grouped.length}",
                    color: Colors.orange,
                    icon: Icons.list,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              "Mock History",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...cards,
          ],
        ),
      );
    }

    // PRACTICE LOGIC (Keep as is, but list items)
    double total = 0;
    int count = 0;
    for (var a in attempts) {
      final score = (a.scoreJson['total'] is int ? a.scoreJson['total'] : 0);
      if (score > 0) {
        total += score;
        count++;
      }
    }
    final avg = count > 0 ? (total / count).toStringAsFixed(1) : "0.0";

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: "Avg AI Score",
                  value: avg,
                  color: Colors.blue,
                  icon: Icons.analytics,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _StatCard(
                  title: "Practiced",
                  value: "${attempts.length}",
                  color: Colors.orange,
                  icon: Icons.list,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            "Practice History",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: attempts.length,
            itemBuilder: (context, index) =>
                _buildAttemptCard(context, attempts[index], isMock),
          ),
        ],
      ),
    );
  }

  Widget _buildAttemptCard(
    BuildContext context,
    InterviewAttempt attempt,
    bool isMock,
  ) {
    final dateStr = DateFormat('MMM d, yyyy').format(attempt.createdAt);
    final score = isMock
        ? (attempt.facultyScore ?? '-')
        : (attempt.scoreJson['total'] ?? 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(child: Icon(isMock ? Icons.school : Icons.code)),
        title: Text(
          attempt.question?.questionText ?? "Question",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(dateStr),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "$score",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              isMock ? "Faculty" : "AI Score",
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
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
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.1), Colors.white],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: isSmallScreen ? 24 : 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: isSmallScreen ? 12 : 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
