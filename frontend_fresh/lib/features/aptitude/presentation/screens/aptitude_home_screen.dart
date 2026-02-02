import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/aptitude_module.dart';
import '../../domain/test_attempt.dart';
import 'test_taking_screen.dart';
import '../controllers/aptitude_controller.dart';
import 'module_detail_screen.dart';
import 'assignments_list_screen.dart';
import 'aptitude_sections.dart';

class AptitudeHomeScreen extends ConsumerWidget {
  const AptitudeHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modulesAsync = ref.watch(aptitudeModulesProvider);
    final statsAsync = ref.watch(aptitudeStatsProvider);
    final assignmentsAsync = ref.watch(myAssignmentsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                if (Navigator.canPop(context))
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.all(8),
                      ),
                    ),
                  ),
                Expanded(
                  child: Text(
                    'Aptitude & Mock Test Center',
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textColor,
                    ),
                  ),
                ),
              ],
            ).animate().fadeIn().slideX(begin: -0.1, end: 0),
            const SizedBox(height: 8),
            Text(
              'Master your skills with practice tests and assignments',
              style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[600]),
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 32),

            // Stats Row
            statsAsync.when(
              data: (stats) => Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Tests Taken',
                      stats['total_tests']?.toString() ?? '0',
                      Icons.assignment_turned_in_rounded,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Avg Score',
                      '${(stats['average_score'] as num? ?? 0).toStringAsFixed(1)}%',
                      Icons.analytics_rounded,
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Highest Score',
                      '${(stats['highest_score'] as num? ?? 0).toStringAsFixed(1)}%',
                      Icons.emoji_events_rounded,
                      Colors.purple,
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
              loading: () => const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const SizedBox(),
            ),

            const SizedBox(height: 40),

            // Async Assignments Content
            assignmentsAsync.when(
              data: (assignments) {
                // Filter Assignments
                final activeAssignments = assignments
                    .where((a) => !a.isExpired && a.completionRate < 1)
                    .toList();

                final recruiterTests = activeAssignments
                    .where(
                      (a) =>
                          a.assignedByRole.toLowerCase().contains('recruiter'),
                    )
                    .toList();

                final collegeTests = activeAssignments
                    .where(
                      (a) => a.assignedByRole.toLowerCase().contains('college'),
                    )
                    .toList();

                if (activeAssignments.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    alignment: Alignment.center,
                    child: Text(
                      'No active assignments found.\nCheck console logs for details.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(color: Colors.grey),
                    ),
                  );
                }

                return Column(
                  children: [
                    // 1. Recruiter Section (Gold/Premium)
                    if (recruiterTests.isNotEmpty) ...[
                      SectionHeaderWidget(
                        title: 'Recruiter Challenges',
                        onViewAll: () => _navigateToViewAll(context),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 220, // Increased height for premium cards
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: recruiterTests.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 16),
                          itemBuilder: (context, index) {
                            return PremiumTestCard(
                              assignment: recruiterTests[index],
                              isRecruiter: true,
                              onStart: () => _startAssignmentTest(
                                context,
                                ref,
                                recruiterTests[index].id,
                                recruiterTests[index].testId,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],

                    // 2. College Section (Clean/Standard)
                    if (collegeTests.isNotEmpty) ...[
                      SectionHeaderWidget(
                        title: 'College Assessments',
                        onViewAll: () => _navigateToViewAll(context),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 220,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: collegeTests.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 16),
                          itemBuilder: (context, index) {
                            return PremiumTestCard(
                              assignment: collegeTests[index],
                              isRecruiter: false,
                              onStart: () => _startAssignmentTest(
                                context,
                                ref,
                                collegeTests[index].id,
                                collegeTests[index].testId,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ],
                ).animate().fadeIn(delay: 300.ms);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Container(
                padding: const EdgeInsets.all(16),
                color: Colors.red.withOpacity(0.1),
                child: Column(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(height: 8),
                    Text(
                      'Error loading assignments: $err',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            // DEBUG: Show ALL fetched assignments
            if (assignmentsAsync.asData?.value.isNotEmpty ?? false)
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(8),
                color: Colors.yellow[50],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DEBUG DATA (All Fetched):',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ...?assignmentsAsync.asData?.value.map(
                      (a) => Text(
                        '• ${a.testTitle} | Role: ${a.assignedByRole} | Dl: ${a.deadline} | Rate: ${a.completionRate} | Exp: ${a.isExpired}',
                      ),
                    ),
                  ],
                ),
              ),

            // 3. Practice Modules (Existing)
            SectionHeaderWidget(title: 'Practice Modules'),
            const SizedBox(height: 16),

            modulesAsync.when(
              data: (modules) => LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount = constraints.maxWidth > 900
                      ? 4
                      : (constraints.maxWidth > 600 ? 3 : 2);
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: 1.1,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: modules.length,
                    itemBuilder: (context, index) {
                      final module = modules[index];
                      return _buildModuleCard(context, module, index);
                    },
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text(
                  'Error loading modules',
                  style: TextStyle(color: Colors.red[300]),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _navigateToViewAll(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AssignmentsListScreen()),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.clayDecoration.copyWith(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Future<void> _startAssignmentTest(
    BuildContext context,
    WidgetRef ref,
    String assignmentId,
    String testId,
  ) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final result = await ref
          .read(aptitudeRepositoryProvider)
          .startTest(
            testId: testId,
            testType: 'assignment',
            assignmentId: assignmentId,
          );

      if (context.mounted) {
        Navigator.pop(context);

        final attempt = result['attempt'] as TestAttempt;
        final settings = result['settings'] as Map<String, dynamic>;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                TestTakingScreen(attempt: attempt, settings: settings),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to start test: $e')));
      }
    }
  }

  Widget _buildModuleCard(
    BuildContext context,
    AptitudeModule module,
    int index,
  ) {
    Color cardColor;
    try {
      cardColor = module.colorCode != null
          ? Color(int.parse(module.colorCode!.replaceAll('#', '0xFF')))
          : Colors.blueAccent;
    } catch (e) {
      cardColor = Colors.blueAccent;
    }

    return Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ModuleDetailScreen(module: module),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: AppTheme.clayDecoration.copyWith(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      module.icon ?? '📝',
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    module.name,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Practice Now',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: cardColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: (400 + (index * 50)).ms)
        .scale(begin: const Offset(0.9, 0.9));
  }
}
