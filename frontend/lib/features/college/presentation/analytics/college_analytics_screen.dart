import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/analytics_models.dart';
import '../../data/college_providers.dart';

class CollegeAnalyticsScreen extends ConsumerWidget {
  const CollegeAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collegeAsync = ref.watch(currentCollegeProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: collegeAsync.when(
        loading: () {
          print('CollegeAnalyticsScreen: currentCollegeProvider LOADING');
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFF97316)),
          );
        },
        error: (error, stack) {
          print('CollegeAnalyticsScreen: currentCollegeProvider ERROR: $error');
          return Center(
            child: Text(
              'Error loading user profile: $error',
              style: const TextStyle(color: Colors.white70),
            ),
          );
        },
        data: (college) {
          if (college == null) {
            print('CollegeAnalyticsScreen: college profile NULL');
            return const Center(
              child: Text(
                'No college profile found',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          final orgId = college['id'] as String;
          print('CollegeAnalyticsScreen: watching analytics for org: $orgId');
          final analyticsAsync = ref.watch(collegeAnalyticsProvider(orgId));

          return analyticsAsync.when(
            loading: () {
              print('CollegeAnalyticsScreen: collegeAnalyticsProvider LOADING');
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFFF97316)),
              );
            },
            error: (error, stack) {
              print('CollegeAnalyticsScreen: analytics error: $error\n$stack');
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Color(0xFFF97316),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading analytics: $error',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        ref.invalidate(collegeAnalyticsProvider(orgId));
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF97316),
                      ),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              );
            },
            data: (analytics) {
              print('CollegeAnalyticsScreen: data READY');
              return _BuildDashboard(analytics: analytics);
            },
          );
        },
      ),
    );
  }
}

class _BuildDashboard extends StatelessWidget {
  final CollegeAnalytics analytics;

  const _BuildDashboard({required this.analytics});

  // Aligned Theme Colors (Brand Focused)
  static const Color navyBackground = Color(
    0xFF030712,
  ); // Deeper, more professional navy
  static const Color cardBackground = Color(0xFF0F172A); // Slate-900 for depth
  static const Color orangeAccent = Color(0xFFFF6B2C); // Richer brand orange
  static const Color blueAccent = Color(0xFF6EC9F5); // From AppTheme.primary
  static const Color successGreen = Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: navyBackground,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 40),

            // Key Metrics
            _buildMetricsGrid(),
            const SizedBox(height: 40),

            // Charts
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _SectionCard(
                    title: 'Recruitment Trends',
                    subtitle: 'Activity over the last 30 days',
                    child: _buildEnrollmentTrendsChart(),
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: _SectionCard(
                    title: 'Student Engagement',
                    subtitle: 'Participation vs Total Students',
                    child: _buildEngagementChart(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Company Info
            _SectionCard(
              title: 'Top Hiring Partners',
              subtitle: 'Performance by organization',
              child: _buildTopCompaniesRecruitment(),
            ),
            const SizedBox(height: 40),

            // Student Info
            if (analytics.recentPlacements.isNotEmpty) ...[
              _SectionCard(
                title: 'Recent Recruitment Activity',
                subtitle: 'Latest updates on student placements',
                child: _buildStudentPlacementTable(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analytics Insights',
              style: GoogleFonts.outfit(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: orangeAccent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: orangeAccent.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.bolt, color: orangeAccent, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Real-time Performance Metrics',
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: orangeAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        _buildRefreshButton(),
      ],
    );
  }

  Widget _buildRefreshButton() {
    return Container(
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: IconButton(
        onPressed: () {},
        icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
        tooltip: 'Sync Data',
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = (constraints.maxWidth - (3 * 24)) / 4;
        return Wrap(
          spacing: 24,
          runSpacing: 24,
          children: [
            _MetricCard(
              title: 'Tests & Assignments',
              value: analytics.activeAssignments.toString(),
              subtitle: 'Active evaluations',
              icon: Icons.assignment_rounded,
              color: blueAccent,
              width: width,
            ),
            _MetricCard(
              title: 'Skill Courses',
              value: analytics.totalCollegeCourses.toString(),
              subtitle: 'Provided by college',
              icon: Icons.school_rounded,
              color: Colors.purpleAccent,
              width: width,
            ),
            _MetricCard(
              title: 'Mock Interviews',
              value: analytics.mockInterviewsTaken.toString(),
              // subtitle hidden
              icon: Icons.video_camera_front_rounded,
              color: orangeAccent,
              width: width,
            ),
            _MetricCard(
              title: 'Success Velocity',
              value: analytics.studentsSelected.toString(),
              subtitle: 'Career selections',
              icon: Icons.auto_graph_rounded,
              color: successGreen,
              trend: '+24%',
              width: width,
            ),
          ],
        );
      },
    );
  }

  Widget _buildEnrollmentTrendsChart() {
    return SizedBox(
      height: 300,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: Colors.white10, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) => Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    value.toInt().toString(),
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ),
                reservedSize: 35,
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) => Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Day ${value.toInt() + 1}',
                    style: const TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ),
              ),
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
              spots: analytics.enrollmentTrends.isEmpty
                  ? [
                      const FlSpot(0, 5),
                      const FlSpot(5, 8),
                      const FlSpot(10, 7),
                      const FlSpot(15, 12),
                    ]
                  : analytics.enrollmentTrends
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
              color: orangeAccent,
              barWidth: 4,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    orangeAccent.withOpacity(0.2),
                    orangeAccent.withOpacity(0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEngagementChart() {
    return SizedBox(
      height: 300,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 100,
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: analytics.engagementMetrics.asMap().entries.map((entry) {
            final percentage = (entry.value.percentage * 100).clamp(0.0, 100.0);
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: percentage,
                  color: entry.value.label.contains('Test')
                      ? blueAccent
                      : entry.value.label.contains('Mock')
                      ? orangeAccent
                      : Colors.purpleAccent,
                  width: 28,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: 100,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ],
            );
          }).toList(),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => cardBackground,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final metric = analytics.engagementMetrics[group.x];
                return BarTooltipItem(
                  '${metric.label}\n${metric.value} Students',
                  GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopCompaniesRecruitment() {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(3),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
        3: FlexColumnWidth(1.5),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(12),
          ),
          children: [
            _buildTableHeader('Partner Organization'),
            _buildTableHeader('Apps'),
            _buildTableHeader('Hires'),
            _buildTableHeader('Success Rate'),
          ],
        ),
        if (analytics.topCompanies.isEmpty)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No active partnerships yet',
                  style: GoogleFonts.outfit(color: Colors.white38),
                ),
              ),
              const SizedBox(),
              const SizedBox(),
              const SizedBox(),
            ],
          )
        else
          ...analytics.topCompanies.map((company) {
            return TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 16,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white10),
                        ),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: cardBackground,
                          backgroundImage: company.logoUrl != null
                              ? NetworkImage(company.logoUrl!)
                              : null,
                          child: company.logoUrl == null
                              ? const Icon(
                                  Icons.business,
                                  size: 16,
                                  color: Colors.white30,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          company.companyName,
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildTableCell(company.applications.toString()),
                _buildTableCell(
                  company.selections.toString(),
                  color: successGreen,
                ),
                _buildTableCell(
                  '${company.selectionRate.toStringAsFixed(1)}%',
                  isTrend: true,
                ),
              ],
            );
          }),
      ],
    );
  }

  Widget _buildStudentPlacementTable() {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2.5),
        1: FlexColumnWidth(1.5),
        2: FlexColumnWidth(1.5),
        3: FlexColumnWidth(1),
        4: FlexColumnWidth(2),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(12),
          ),
          children: [
            _buildTableHeader('Student Professional'),
            _buildTableHeader('Department'),
            _buildTableHeader('Current Status'),
            _buildTableHeader('Mocks'),
            _buildTableHeader('Assigned Company'),
          ],
        ),
        if (analytics.recentPlacements.isEmpty)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No recent recruitment activity',
                  style: GoogleFonts.outfit(color: Colors.white38),
                ),
              ),
              const SizedBox(),
              const SizedBox(),
              const SizedBox(),
              const SizedBox(),
            ],
          )
        else
          ...analytics.recentPlacements.map((student) {
            final Color statusColor =
                student.status.toLowerCase() == 'placed' ||
                    student.status.toLowerCase() == 'hired'
                ? successGreen
                : orangeAccent;
            return TableRow(
              children: [
                _buildTableCell(student.studentName, isMain: true),
                _buildTableCell(student.department ?? 'General'),
                _buildStatusCell(student.status.toUpperCase(), statusColor),
                _buildTableCell(student.mockAttempts.toString()),
                _buildTableCell(student.placedCompany ?? '-', isAccent: true),
              ],
            );
          }),
      ],
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.outfit(
          fontWeight: FontWeight.bold,
          fontSize: 11,
          color: Colors.white38,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildTableCell(
    String text, {
    Color? color,
    bool isMain = false,
    bool isAccent = false,
    bool isTrend = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Text(
        text,
        style: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: isMain ? FontWeight.w600 : FontWeight.w400,
          color:
              color ??
              (isAccent
                  ? blueAccent
                  : (isTrend ? successGreen : Colors.white70)),
        ),
      ),
    );
  }

  Widget _buildStatusCell(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Text(
              text,
              style: GoogleFonts.outfit(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _BuildDashboard.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  color: _BuildDashboard.orangeAccent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: Colors.white38,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          child,
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final String? trend;
  final double width;

  const _MetricCard({
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
    this.trend,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _BuildDashboard.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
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
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              if (trend != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _BuildDashboard.successGreen.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.trending_up,
                        color: _BuildDashboard.successGreen,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        trend!,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _BuildDashboard.successGreen,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: GoogleFonts.outfit(fontSize: 12, color: Colors.white24),
            ),
          ],
        ],
      ),
    );
  }
}
