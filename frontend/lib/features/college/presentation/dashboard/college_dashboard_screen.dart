import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_theme.dart';
import 'widgets/active_drives_panel.dart';
import 'widgets/college_sidebar.dart';
import 'widgets/company_requests_panel.dart';
import 'widgets/dashboard_stats_card.dart';
import 'widgets/student_snapshot_panel.dart';
import '../team/team_management_screen.dart';
import '../students/student_management_screen.dart';
import '../students/student_management_debug.dart';
import '../students/student_test_simple.dart';
import '../settings/college_settings_screen.dart';
import '../events/events_manager_screen.dart';
import '../assessments/skill_assessments_screen.dart';
import '../assessments/question_bank_screen.dart'; // Verified Import
import '../feed/college_feed_screen.dart'; // Verified Import
import 'widgets/feed_preview_widget.dart'; // New Import
import '../../../networking/presentation/screens/network_screen.dart';
import '../../data/college_providers.dart';
import '../../../interview/presentation/college/college_interview_dashboard.dart';
import 'manage_learning_courses_screen.dart';
import '../analytics/college_analytics_screen.dart';

class CollegeDashboardScreen extends ConsumerStatefulWidget {
  const CollegeDashboardScreen({super.key});

  @override
  ConsumerState<CollegeDashboardScreen> createState() =>
      _CollegeDashboardScreenState();
}

class _CollegeDashboardScreenState
    extends ConsumerState<CollegeDashboardScreen> {
  int _selectedIndex = 0;
  bool _isSidebarCollapsed = false;
  bool _isInit = true; // To track if we've checked screen size

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final width = MediaQuery.of(context).size.width;
      if (width < 1100) {
        _isSidebarCollapsed = true;
      }
      _isInit = false;
    }
  }

  // Placeholder Screens for navigation
  // Note: These MUST match the CollegeSidebar indices exactly (0-29)
  final List<Widget> _screens = [
    // 0. Dashboard Home
    const _DashboardHomeContent(),
    // 1. Team & Roles
    const TeamManagementScreen(),
    // 2. Students
    const StudentManagementScreen(),
    // 3. Placement Drives
    const Center(child: Text("Placement Drives Module")),
    // 4. Resume Hub
    const Center(child: Text("Resume Hub Module")),
    // 5. Skill Assessments
    const SkillAssessmentsScreen(),
    // 6. Interview Management
    const CollegeInterviewDashboard(),
    // 7. Learning Paths
    const Center(child: Text("Learning Paths Module")),
    // 8. Skill Validation
    const Center(child: Text("Skill Validation Module")),
    // 9. Certifications
    const Center(child: Text("Certifications Module")),
    // 10. Events Manager
    const EventsManagerScreen(),
    // 11. Hackathons
    const Center(child: Text("Hackathons Module")),
    // 12. Workshops
    const Center(child: Text("Workshops Module")),
    // 13. Guest Lectures
    // 13. Guest Lectures
    const Center(child: Text("Guest Lectures Module")),
    // 14. Company Network
    const Center(child: Text("Company Network Module")),
    // 15. Alumni Connect
    const Center(child: Text("Alumni Connect Module")),
    // 16. Mentorship
    const Center(child: Text("Mentorship Module")),
    // 17. Campus Feed
    const CollegeFeedScreen(),
    // 18. Messaging Hub
    // 19. Messaging Hub
    const NetworkScreen(),
    // 20. Notifications
    // 20. Notifications - should satisfy index 19?? NO wait, we removed 9.
    // 17. Campus Feed (index 17) -> was 18
    // 18. Network (index 18) -> was 19
    // 19. Notifications (index 19) -> was 20
    const Center(child: Text("Notifications Module")),
    // 20. Analytics Dashboard
    const CollegeAnalyticsScreen(),
    // 21. Placement Reports
    const Center(child: Text("Placement Reports Module")),
    // 22. Skill Analytics
    const Center(child: Text("Skill Analytics Module")),
    // 23. NAAC Reports
    const Center(child: Text("NAAC Reports Module")),
    // 24. Question Bank
    const QuestionBankScreen(),
    // 25. Learning Content
    // 25. Learning Content
    const ManageLearningCoursesScreen(),
    // 26. Templates
    const Center(child: Text("Templates Module")),
    // 27. Documents
    const Center(child: Text("Documents Module")),
    // 28. Settings
    const CollegeSettingsScreen(),

    // -- HIDDEN SCREENS (Accessed via App Bar actions) --
    // 30. Students Debug
    const StudentManagementDebug(),
    // 31. Students Simple Test
    const StudentTestSimple(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Row(
        children: [
          // Sidebar
          CollegeSidebar(
            selectedIndex: _selectedIndex > 28 ? 2 : _selectedIndex,
            isCollapsed: _isSidebarCollapsed,
            onToggleCollapse: () {
              setState(() => _isSidebarCollapsed = !_isSidebarCollapsed);
            },
            onItemSelected: (index) {
              if (index == 30) {
                // Logout
                _handleLogout();
              } else {
                setState(() => _selectedIndex = index);
              }
            },
          ),

          // Main Content
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _screens.asMap().containsKey(_selectedIndex)
                  ? _screens[_selectedIndex]
                  : Center(
                      child: Text("Screen index $_selectedIndex not found"),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      try {
        await Supabase.instance.client.auth.signOut();
        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error signing out: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

class _DashboardHomeContent extends ConsumerStatefulWidget {
  const _DashboardHomeContent();

  @override
  ConsumerState<_DashboardHomeContent> createState() =>
      _DashboardHomeContentState();
}

class _DashboardHomeContentState extends ConsumerState<_DashboardHomeContent> {
  Map<String, dynamic>? _orgData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOrgData();
  }

  Future<void> _fetchOrgData() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final repo = ref.read(collegeRepositoryProvider);
        final org = await repo.getOrganizationByUserId(user.id);
        if (mounted) {
          setState(() {
            _orgData = org;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/login', (route) => false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading college data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleLogout() async {
    // Reuse specific logout logic if needed, or trigger parent
    await Supabase.instance.client.auth.signOut();
    if (mounted) context.go('/');
  }

  Color _getPrimaryColor() {
    if (_orgData != null && _orgData!['primary_color'] != null) {
      try {
        String hex = _orgData!['primary_color'].replaceAll('#', '');
        if (hex.length == 6) {
          return Color(int.parse('0xFF$hex'));
        }
      } catch (_) {}
    }
    return AppTheme.primaryColor;
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final userName =
        user?.userMetadata?['full_name'] ??
        user?.email?.split('@')[0] ??
        'College Admin';
    final collegeName = _orgData?['name'] ?? 'Loading...';
    final primaryColor = _getPrimaryColor();
    final isSetupComplete =
        _orgData != null && _orgData!['description'] != null;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        final padding = isMobile ? 16.0 : 32.0;

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // A. Top Bar
              // A. Top Bar - Responsive Layout
              LayoutBuilder(
                builder: (context, constraints) {
                  final isSmallScreen = constraints.maxWidth < 800;

                  if (isSmallScreen) {
                    // Mobile/Tablet: Stacked Layout
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Welcome Text Section
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              collegeName,
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Welcome, $userName',
                              style: GoogleFonts.outfit(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // 2. Actions Row (Scrollable if needed, or wrapped)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () {},
                                icon: Stack(
                                  children: [
                                    const Icon(
                                      Icons.notifications_outlined,
                                      size: 28,
                                    ),
                                    Positioned(
                                      right: 2,
                                      top: 2,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Debug button for student management
                              IconButton(
                                onPressed: () {
                                  if (context.mounted) {
                                    final dashboardState = context
                                        .findAncestorStateOfType<
                                          _CollegeDashboardScreenState
                                        >();
                                    dashboardState?.setState(() {
                                      dashboardState._selectedIndex = 30;
                                    });
                                  }
                                },
                                icon: const Icon(Icons.bug_report, size: 24),
                                tooltip: 'Debug Students',
                              ),
                              const SizedBox(width: 8),
                              // Simple test button
                              IconButton(
                                onPressed: () {
                                  if (context.mounted) {
                                    final dashboardState = context
                                        .findAncestorStateOfType<
                                          _CollegeDashboardScreenState
                                        >();
                                    dashboardState?.setState(() {
                                      dashboardState._selectedIndex = 31;
                                    });
                                  }
                                },
                                icon: const Icon(Icons.science, size: 24),
                                tooltip: 'Simple Test',
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: _handleLogout,
                                icon: const Icon(
                                  Icons.logout_rounded,
                                  size: 24,
                                ),
                                tooltip: 'Sign Out',
                              ),
                              const SizedBox(width: 16),
                              GestureDetector(
                                onTap: _handleLogout,
                                child: CircleAvatar(
                                  radius: 20,
                                  backgroundImage:
                                      _orgData != null &&
                                          _orgData!['logo_url'] != null
                                      ? NetworkImage(_orgData!['logo_url'])
                                      : null,
                                  backgroundColor: primaryColor,
                                  child: _orgData?['logo_url'] == null
                                      ? Text(
                                          userName[0].toUpperCase(),
                                          style: GoogleFonts.outfit(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  } else {
                    // Desktop: Row Layout (Existing)
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                collegeName,
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'Welcome, $userName',
                                    style: GoogleFonts.outfit(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: primaryColor.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Admin Portal',
                                      style: GoogleFonts.outfit(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {},
                              icon: Stack(
                                children: [
                                  const Icon(
                                    Icons.notifications_outlined,
                                    size: 28,
                                  ),
                                  Positioned(
                                    right: 2,
                                    top: 2,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Debug button for student management
                            IconButton(
                              onPressed: () {
                                if (context.mounted) {
                                  final dashboardState = context
                                      .findAncestorStateOfType<
                                        _CollegeDashboardScreenState
                                      >();
                                  dashboardState?.setState(() {
                                    dashboardState._selectedIndex = 30;
                                  });
                                }
                              },
                              icon: const Icon(Icons.bug_report, size: 24),
                              tooltip: 'Debug Students',
                            ),
                            const SizedBox(width: 8),
                            // Simple test button
                            IconButton(
                              onPressed: () {
                                if (context.mounted) {
                                  final dashboardState = context
                                      .findAncestorStateOfType<
                                        _CollegeDashboardScreenState
                                      >();
                                  dashboardState?.setState(() {
                                    dashboardState._selectedIndex = 31;
                                  });
                                }
                              },
                              icon: const Icon(Icons.science, size: 24),
                              tooltip: 'Simple Test',
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: _handleLogout,
                              icon: const Icon(Icons.logout_rounded, size: 24),
                              tooltip: 'Sign Out',
                            ),
                            const SizedBox(width: 16),
                            GestureDetector(
                              onTap: _handleLogout,
                              child: CircleAvatar(
                                radius: 20,
                                backgroundImage:
                                    _orgData != null &&
                                        _orgData!['logo_url'] != null
                                    ? NetworkImage(_orgData!['logo_url'])
                                    : null,
                                backgroundColor: primaryColor,
                                child: _orgData?['logo_url'] == null
                                    ? Text(
                                        userName[0].toUpperCase(),
                                        style: GoogleFonts.outfit(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                },
              ),

              const SizedBox(height: 32),

              // Setup Banner (Conditional)
              if (!isSetupComplete) ...[
                GestureDetector(
                  onTap: () => context.push('/college-setup'),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    margin: const EdgeInsets.only(bottom: 32),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          primaryColor,
                          primaryColor.withValues(alpha: 0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.rocket_launch_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Complete your Campus Profile',
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Set up departments, programs, and branding to unlock full features.',
                                style: GoogleFonts.outfit(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Resume Setup',
                            style: GoogleFonts.outfit(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // B. Highlight Cards - Real Data from Database
              Consumer(
                builder: (context, ref, child) {
                  final studentStatsAsync = ref.watch(studentStatsProvider);
                  final eventStatsAsync = ref.watch(eventStatsProvider);

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      return Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        alignment: WrapAlignment.start,
                        children: [
                          _buildStatCardWrapper(
                            context,
                            studentStatsAsync.when(
                              data: (stats) => DashboardStatsCard(
                                title: 'Total Students',
                                value: '${stats['total_students'] ?? 0}',
                                subtitle: 'Registered',
                                icon: Icons.people_outline_rounded,
                                color: Colors.blue,
                                onTap: () {},
                              ),
                              loading: () => DashboardStatsCard(
                                title: 'Total Students',
                                value: '...',
                                subtitle: 'Loading',
                                icon: Icons.people_outline_rounded,
                                color: Colors.blue,
                                onTap: () {},
                              ),
                              error: (_, __) => DashboardStatsCard(
                                title: 'Total Students',
                                value: '0',
                                subtitle: 'Error',
                                icon: Icons.people_outline_rounded,
                                color: Colors.blue,
                                onTap: () {},
                              ),
                            ),
                            constraints.maxWidth,
                          ),
                          _buildStatCardWrapper(
                            context,
                            studentStatsAsync.when(
                              data: (stats) => DashboardStatsCard(
                                title: 'Placement Rate',
                                value: '${stats['placement_rate'] ?? 0}%',
                                subtitle: 'Target: 100%',
                                icon: Icons.trending_up_rounded,
                                color: Colors.green,
                                onTap: () {},
                              ),
                              loading: () => DashboardStatsCard(
                                title: 'Placement Rate',
                                value: '...',
                                subtitle: 'Loading',
                                icon: Icons.trending_up_rounded,
                                color: Colors.green,
                                onTap: () {},
                              ),
                              error: (_, __) => DashboardStatsCard(
                                title: 'Placement Rate',
                                value: '0%',
                                subtitle: 'Error',
                                icon: Icons.trending_up_rounded,
                                color: Colors.green,
                                onTap: () {},
                              ),
                            ),
                            constraints.maxWidth,
                          ),
                          _buildStatCardWrapper(
                            context,
                            eventStatsAsync.when(
                              data: (stats) => DashboardStatsCard(
                                title: 'Active Events',
                                value: '${stats['active_events'] ?? 0}',
                                subtitle: 'Ongoing',
                                icon: Icons.event_rounded,
                                color: Colors.orange,
                                onTap: () {},
                              ),
                              loading: () => DashboardStatsCard(
                                title: 'Active Events',
                                value: '...',
                                subtitle: 'Loading',
                                icon: Icons.event_rounded,
                                color: Colors.orange,
                                onTap: () {},
                              ),
                              error: (_, __) => DashboardStatsCard(
                                title: 'Active Events',
                                value: '0',
                                subtitle: 'Error',
                                icon: Icons.event_rounded,
                                color: Colors.orange,
                                onTap: () {},
                              ),
                            ),
                            constraints.maxWidth,
                          ),
                          _buildStatCardWrapper(
                            context,
                            studentStatsAsync.when(
                              data: (stats) => DashboardStatsCard(
                                title: 'Active Students',
                                value: '${stats['active_students'] ?? 0}',
                                subtitle: 'Seeking Jobs',
                                icon: Icons.business_rounded,
                                color: Colors.purple,
                                onTap: () {},
                              ),
                              loading: () => DashboardStatsCard(
                                title: 'Active Students',
                                value: '...',
                                subtitle: 'Loading',
                                icon: Icons.business_rounded,
                                color: Colors.purple,
                                onTap: () {},
                              ),
                              error: (_, __) => DashboardStatsCard(
                                title: 'Active Students',
                                value: '0',
                                subtitle: 'Error',
                                icon: Icons.business_rounded,
                                color: Colors.purple,
                                onTap: () {},
                              ),
                            ),
                            constraints.maxWidth,
                          ),
                        ],
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 32),

              // C. Main Panels
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 1100) {
                    final isMobile = constraints.maxWidth < 900;
                    return Column(
                      children: [
                        FeedPreviewWidget(
                          orgData: _orgData,
                          onViewAll: () {
                            if (context.mounted) {
                              final dashboardState = context
                                  .findAncestorStateOfType<
                                    _CollegeDashboardScreenState
                                  >();
                              dashboardState?.setState(() {
                                dashboardState._selectedIndex = 18;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 24),
                        const ActiveDrivesPanel(),
                        const SizedBox(height: 24),
                        if (isMobile) ...[
                          const StudentSnapshotPanel(),
                          const SizedBox(height: 24),
                          const CompanyRequestsPanel(),
                        ] else
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Expanded(child: StudentSnapshotPanel()),
                              const SizedBox(width: 24),
                              const Expanded(child: CompanyRequestsPanel()),
                            ],
                          ),
                      ],
                    );
                  } else {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              FeedPreviewWidget(
                                orgData: _orgData,
                                onViewAll: () {
                                  if (context.mounted) {
                                    final dashboardState = context
                                        .findAncestorStateOfType<
                                          _CollegeDashboardScreenState
                                        >();
                                    dashboardState?.setState(() {
                                      dashboardState._selectedIndex = 18;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 24),
                              const ActiveDrivesPanel(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 3,
                          child: Column(
                            mainAxisSize: MainAxisSize.min, // shrink wrap
                            children: [
                              const StudentSnapshotPanel(),
                              const SizedBox(height: 24),
                              const CompanyRequestsPanel(),
                            ],
                          ),
                        ),
                      ],
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCardWrapper(
    BuildContext context,
    Widget child,
    double totalWidth,
  ) {
    double width;
    if (totalWidth > 1200) {
      width = (totalWidth - (3 * 20)) / 4;
    } else if (totalWidth > 700) {
      width = (totalWidth - 20) / 2;
    } else {
      width = totalWidth;
    }
    // Remove strict 250px floor to prevent overflow on very small devices.
    // The stats card is now flexible enough to handle smaller widths.
    return SizedBox(width: width, child: child);
  }
}
