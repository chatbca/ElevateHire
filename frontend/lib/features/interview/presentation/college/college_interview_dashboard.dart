import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'student_analytics_screen.dart';
import 'manage_mocks_screen.dart';
import 'manage_questions_screen.dart';
import 'manage_content_screen.dart';
import 'manage_categories_screen.dart';

import '../../domain/interview_models.dart';
import '../../data/interview_repository.dart';
import '../interview_providers.dart';

class CollegeInterviewDashboard extends ConsumerWidget {
  const CollegeInterviewDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interviewRepo = ref.watch(interviewRepositoryProvider);

    return FutureBuilder<List<InterviewAttempt>>(
      future: interviewRepo.getAllInterviews(),
      builder: (context, snapshot) {
        // Default values while loading or on error
        String studentsPracticing = "-";
        String pendingReviews = "-";

        if (snapshot.hasData) {
          final interviews = snapshot.data!;
          // Calculate Stats
          final uniqueStudents = interviews
              .map((e) => e.studentId)
              .toSet()
              .length;
          final pending = interviews
              .where(
                (e) => e.status == 'Pending' || e.status == 'Pending Review',
              )
              .length; // Check for both pending statuses

          studentsPracticing = uniqueStudents.toString();
          pendingReviews = pending.toString();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: "Students\nPracticing",
                      value: studentsPracticing,
                      icon: Icons.people,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      title: "Pending\nReviews",
                      value: pendingReviews,
                      icon: Icons.rate_review,
                      color: Colors.orange,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StudentAnalyticsScreen(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                "Management",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildActionTile(
                context,
                title: "Student Analytics",
                subtitle: "View performance and history",
                icon: Icons.analytics,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentAnalyticsScreen(),
                    ),
                  );
                },
              ),
              _buildActionTile(
                context,
                title: "Set and Evaluate mock",
                subtitle: "Create and manage mock tests",
                icon: Icons.timer_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageMocksScreen(),
                    ),
                  );
                },
              ),
              _buildActionTile(
                context,
                title: "Design Practice",
                subtitle: "Create new topics & practice sets",
                icon: Icons.design_services,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageCategoriesScreen(),
                    ),
                  );
                },
              ),
              _buildActionTile(
                context,
                title: "Manage Questions",
                subtitle: "Add questions & expected keywords",
                icon: Icons.question_answer,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageQuestionsScreen(),
                    ),
                  );
                },
              ),
              _buildActionTile(
                context,
                title: "Learning Content",
                subtitle: "Upload materials & videos",
                icon: Icons.library_books,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageContentScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16), // Reduced padding
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Fit content
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                // Optional: Add trend arrow or something if needed
                if (onTap != null)
                  Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: Colors.grey.shade400,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blueGrey),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle, style: GoogleFonts.poppins(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
