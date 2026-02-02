import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/analytics_repository.dart';
import '../../domain/analytics_models.dart';
import '../../data/college_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Provider for analytics repository
final analyticsRepositoryProvider = Provider<CollegeAnalyticsRepository>((ref) {
  return CollegeAnalyticsRepository(Supabase.instance.client);
});

// Provider for college analytics
final collegeAnalyticsProvider =
    FutureProvider.family<CollegeAnalytics, String>((
      ref,
      organizationId,
    ) async {
      final repo = ref.read(analyticsRepositoryProvider);
      return await repo.getCollegeAnalytics(organizationId);
    });

class CollegeAnalyticsScreen extends ConsumerWidget {
  const CollegeAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collegeAsync = ref.watch(currentCollegeProvider);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: collegeAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('Error loading user profile: $error')),
        data: (college) {
          if (college == null) {
            return const Center(child: Text('No college profile found'));
          }

          final orgId = college['id'] as String;
          final analyticsAsync = ref.watch(collegeAnalyticsProvider(orgId));

          return analyticsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error loading analytics: $error'),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      ref.invalidate(collegeAnalyticsProvider(orgId));
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (analytics) => _BuildDashboard(analytics: analytics),
          );
        },
      ),
    );
  }
}

class _BuildDashboard extends StatelessWidget {
  final CollegeAnalytics analytics;

  const _BuildDashboard({required this.analytics});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analytics Dashboard',
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Real-time insights into your learning programs',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  // Refresh data
                },
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Key Metrics Grid
          _buildMetricsGrid(),
          const SizedBox(height: 32),

          // Charts Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildEnrollmentTrendsChart()),
              const SizedBox(width: 24),
              Expanded(child: _buildCompletionRateCard()),
            ],
          ),
          const SizedBox(height: 32),

          // Top Courses Table
          _buildTopCoursesSection(),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      children: [
        _buildMetricCard(
          title: 'Total Students',
          value: analytics.totalStudents.toString(),
          subtitle: '${analytics.activeStudents} active (7 days)',
          icon: Icons.people_outline_rounded,
          color: Colors.blue,
          trend: '+5.2%',
        ),
        _buildMetricCard(
          title: 'Total Enrollments',
          value: analytics.totalEnrollments.toString(),
          subtitle: 'Across ${analytics.totalCourses} courses',
          icon: Icons.school_outlined,
          color: Colors.purple,
          trend: '+12.3%',
        ),
        _buildMetricCard(
          title: 'Completion Rate',
          value: '${analytics.averageCompletionRate.toStringAsFixed(1)}%',
          subtitle: '${analytics.completedCourses} completed',
          icon: Icons.check_circle_outline,
          color: Colors.green,
          trend: '+2.1%',
        ),
        _buildMetricCard(
          title: 'Avg. Progress',
          value: '${analytics.averageProgress.toStringAsFixed(0)}%',
          subtitle: 'Overall learning progress',
          icon: Icons.trending_up_rounded,
          color: Colors.orange,
        ),
        _buildMetricCard(
          title: 'Assessments Taken',
          value: analytics.assessmentsTaken.toString(),
          subtitle:
              'Avg score: ${analytics.averageAssessmentScore.toStringAsFixed(1)}%',
          icon: Icons.quiz_outlined,
          color: Colors.teal,
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    String? trend,
  }) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(20),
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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              if (trend != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    trend,
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildEnrollmentTrendsChart() {
    return Container(
      padding: const EdgeInsets.all(24),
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
        children: [
          Text(
            'Enrollment Trends (Last 30 Days)',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true, drawVerticalLine: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 30),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: analytics.enrollmentTrends
                        .asMap()
                        .entries
                        .map(
                          (e) => FlSpot(
                            e.key.toDouble(),
                            e.value.enrollments.toDouble(),
                          ),
                        )
                        .toList(),
                    isCurved: true,
                    color: AppTheme.primaryColor,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppTheme.primaryColor.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionRateCard() {
    return Container(
      padding: const EdgeInsets.all(24),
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
        children: [
          Text(
            'Completion Rate',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 60,
                    sections: [
                      PieChartSectionData(
                        value: analytics.completedCourses.toDouble(),
                        color: Colors.green,
                        title: '${analytics.completedCourses}',
                        radius: 40,
                        titleStyle: GoogleFonts.outfit(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      PieChartSectionData(
                        value:
                            (analytics.totalEnrollments -
                                    analytics.completedCourses)
                                .toDouble(),
                        color: Colors.grey[300],
                        title:
                            '${analytics.totalEnrollments - analytics.completedCourses}',
                        radius: 40,
                        titleStyle: GoogleFonts.outfit(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${analytics.averageCompletionRate.toStringAsFixed(1)}%',
                      style: GoogleFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Completed',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCoursesSection() {
    return Container(
      padding: const EdgeInsets.all(24),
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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Top Performing Courses',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.arrow_forward),
                label: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(3),
              1: FlexColumnWidth(1.5),
              2: FlexColumnWidth(1.5),
              3: FlexColumnWidth(1.5),
              4: FlexColumnWidth(1.5),
            },
            children: [
              TableRow(
                children: [
                  _buildTableHeader('Course'),
                  _buildTableHeader('Enrollments'),
                  _buildTableHeader('Completion'),
                  _buildTableHeader('Avg. Progress'),
                  _buildTableHeader('At Risk'),
                ],
              ),
              ...analytics.topCourses.take(5).map((course) {
                return TableRow(
                  children: [
                    _buildTableCell(course.courseTitle),
                    _buildTableCell(course.totalEnrollments.toString()),
                    _buildTableCell(
                      '${course.completionRate.toStringAsFixed(1)}%',
                    ),
                    _buildTableCell(
                      '${course.averageProgress.toStringAsFixed(0)}%',
                    ),
                    _buildTableCell(
                      course.atRiskStudents.toString(),
                      color: course.atRiskStudents > 0
                          ? Colors.orange
                          : Colors.green,
                    ),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: Colors.grey[700],
        ),
      ),
    );
  }

  Widget _buildTableCell(String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: GoogleFonts.outfit(fontSize: 14, color: color ?? Colors.black87),
      ),
    );
  }
}
