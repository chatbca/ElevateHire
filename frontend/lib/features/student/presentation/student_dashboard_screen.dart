import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_theme.dart';
import 'student_profile_screen_simple.dart';
import 'resume_builder_launcher.dart';
import 'certifications_screen.dart';
import 'widgets/student_sidebar.dart';

import 'widgets/recent_activities_panel.dart';
import 'widgets/upcoming_events_panel.dart';
import 'widgets/quick_actions_panel.dart';
import 'widgets/social_feed_panel.dart';
import 'widgets/dashboard_stats_panel.dart';
import '../../aptitude/presentation/screens/aptitude_home_screen.dart';
import '../../networking/presentation/screens/network_screen.dart';
import '../../interview/presentation/interview_landing_screen.dart';
import '../../interview/presentation/practice_arena_screen.dart';
import 'learning_catalog_screen.dart';

class StudentDashboardScreen extends ConsumerStatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  ConsumerState<StudentDashboardScreen> createState() =>
      _StudentDashboardScreenState();
}

class _StudentDashboardScreenState
    extends ConsumerState<StudentDashboardScreen> {
  int _selectedIndex = 0;
  bool _isSidebarCollapsed = true;

  // Placeholder Screens for navigation
  List<Widget> get _screens => [
    // 0. Dashboard Home
    const _StudentDashboardHomeContent(),
    // 1. My Profile
    Builder(
      builder: (context) {
        return const StudentProfileScreenSimple();
      },
    ),
    // 2. Resume Builder
    const ResumeBuilderLauncher(),
    // 3. Job Applications
    const Center(child: Text("Job Applications Module")),
    // 4. Interview Prep
    const InterviewLandingScreen(),
    // 5. Skill Assessments
    const Center(child: Text("Skill Assessments Module")),
    // 6. Learning Paths
    // 6. Learning Paths Hub
    const LearningCatalogScreen(),
    // 7. Certifications
    const CertificationsScreen(),
    // 8. Practice Arena Hub
    const PracticeArenaScreen(),
    // 9. Mock Tests
    const AptitudeHomeScreen(),
    // 10. Campus Events
    const Center(child: Text("Campus Events Module")),
    // 11. Hackathons
    const Center(child: Text("Hackathons Module")),
    // 12. Workshops
    const Center(child: Text("Workshops Module")),
    // 13. Webinars
    const Center(child: Text("Webinars Module")),
    // 14. Alumni Network
    const Center(child: Text("Alumni Network Module")),
    // 15. Mentorship
    const Center(child: Text("Mentorship Module")),
    // 16. Study Groups
    const Center(child: Text("Study Groups Module")),
    // 17. Messages
    // 17. Messages
    const NetworkScreen(),
    // 18. My Progress
    const Center(child: Text("My Progress Module")),
    // 19. Achievements
    const Center(child: Text("Achievements Module")),
    // 20. Skill Analytics
    const Center(child: Text("Skill Analytics Module")),
    // 21. Notifications
    const Center(child: Text("Notifications Module")),
    // 22. Settings
    const Center(child: Text("Settings Module")),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 900;

        return Scaffold(
          backgroundColor: Colors.grey[50],
          // Use Drawer on mobile
          drawer: isMobile
              ? Drawer(
                  width: 300,
                  child: StudentSidebar(
                    selectedIndex: _selectedIndex,
                    isCollapsed: false, // Always expanded in drawer
                    isMobile: true, // New flag to hide collapse button
                    onToggleCollapse: () {}, // Noop in drawer
                    onItemSelected: (index) {
                      if (index == 23) {
                        _handleLogout();
                      } else {
                        setState(() => _selectedIndex = index);
                        Navigator.pop(context); // Close drawer
                      }
                    },
                  ),
                )
              : null,
          body: Row(
            children: [
              // Sidebar only on Desktop
              if (!isMobile)
                StudentSidebar(
                  selectedIndex: _selectedIndex,
                  isCollapsed: _isSidebarCollapsed,
                  onToggleCollapse: () {
                    setState(() => _isSidebarCollapsed = !_isSidebarCollapsed);
                  },
                  onItemSelected: (index) {
                    if (index == 23) {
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
                  child: KeyedSubtree(
                    key: ValueKey(_selectedIndex),
                    child: _selectedIndex < _screens.length
                        ? _screens[_selectedIndex]
                        : _screens[0],
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
            (route) => false,
          );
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

class _StudentDashboardHomeContent extends ConsumerStatefulWidget {
  const _StudentDashboardHomeContent();

  @override
  ConsumerState<_StudentDashboardHomeContent> createState() =>
      _StudentDashboardHomeContentState();
}

class _StudentDashboardHomeContentState
    extends ConsumerState<_StudentDashboardHomeContent> {
  Map<String, dynamic>? _studentProfile;
  Map<String, dynamic>? _collegeInfo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStudentProfile();
  }

  Future<void> _loadStudentProfile() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      print('Loading profile for user: ${user.id}');

      // First get the basic profile
      final profileResponse = await Supabase.instance.client
          .from('profiles')
          .select('*')
          .eq('id', user.id)
          .single();

      print('Profile data: $profileResponse');

      // Then get related data separately if IDs exist
      Map<String, dynamic> enrichedProfile = Map<String, dynamic>.from(
        profileResponse,
      );

      // Get organization info if organization_id exists
      if (profileResponse['organization_id'] != null) {
        try {
          print(
            'Loading organization with ID: ${profileResponse['organization_id']}',
          );
          final orgResponse = await Supabase.instance.client
              .from('organizations')
              .select('name, type, logo_url')
              .eq('id', profileResponse['organization_id'])
              .single();
          enrichedProfile['organization'] = orgResponse;
          print('Organization loaded: $orgResponse');
        } catch (e) {
          print('Organization not found: $e');
          // Organization not found, continue without it
        }
      } else {
        print('No organization_id found in profile');
      }

      // Get department info if department_id exists
      if (profileResponse['department_id'] != null) {
        try {
          final deptResponse = await Supabase.instance.client
              .from('college_departments')
              .select('name')
              .eq('id', profileResponse['department_id'])
              .single();
          enrichedProfile['college_departments'] = deptResponse;
        } catch (e) {
          // Department not found, continue without it
        }
      }

      // Get program info if program_id exists
      if (profileResponse['program_id'] != null) {
        try {
          final programResponse = await Supabase.instance.client
              .from('college_programs')
              .select('name, duration_years')
              .eq('id', profileResponse['program_id'])
              .single();
          enrichedProfile['college_programs'] = programResponse;
        } catch (e) {
          // Program not found, continue without it
        }
      }

      // Get batch info if batch_id exists
      if (profileResponse['batch_id'] != null) {
        try {
          final batchResponse = await Supabase.instance.client
              .from('college_batches')
              .select('name, start_year, end_year')
              .eq('id', profileResponse['batch_id'])
              .single();
          enrichedProfile['college_batches'] = batchResponse;
        } catch (e) {
          // Batch not found, continue without it
        }
      }

      setState(() {
        _studentProfile = enrichedProfile;
        _collegeInfo = enrichedProfile['organization'];
        _isLoading = false;
      });

      if (_collegeInfo == null) {
        print('COLLEGE INFO NOT LOADING: No organization data found');
      } else {
        print('College info loaded successfully: ${_collegeInfo!['name']}');
      }
    } catch (e) {
      print('Error loading student profile: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading profile: $e'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Retry',
              onPressed: _loadStudentProfile,
            ),
          ),
        );
      }
    }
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
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
            (route) => false,
          );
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

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final userName =
        _studentProfile?['full_name'] ??
        user?.userMetadata?['full_name'] ??
        user?.email?.split('@')[0] ??
        'Student';
    final collegeName = _collegeInfo?['name'] ?? 'Your College';

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final isMobile = MediaQuery.of(context).size.width < 800;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reponsive Header
          if (isMobile)
            // MOBILE HEADER: Stacked
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: Menu (Left) + Actions (Right)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Menu Button
                    if (Scaffold.maybeOf(context)?.hasDrawer ?? false)
                      IconButton(
                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                        },
                        icon: const Icon(Icons.menu_rounded, size: 28),
                      )
                    else
                      const SizedBox.shrink(),

                    // Right Actions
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
                        IconButton(
                          onPressed: _handleLogout,
                          icon: const Icon(Icons.logout_rounded, size: 24),
                          tooltip: 'Sign Out',
                        ),
                        const SizedBox(width: 16),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const StudentProfileScreenSimple(),
                              ),
                            );
                          },
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundImage:
                                    _studentProfile?['profile_photo_url'] !=
                                            null &&
                                        _studentProfile!['profile_photo_url']
                                            .isNotEmpty
                                    ? NetworkImage(
                                        _studentProfile!['profile_photo_url'],
                                      )
                                    : null,
                                backgroundColor: AppTheme.primaryColor,
                                child:
                                    _studentProfile?['profile_photo_url'] ==
                                            null ||
                                        _studentProfile!['profile_photo_url']
                                            .isEmpty
                                    ? Text(
                                        userName.isNotEmpty
                                            ? userName[0].toUpperCase()
                                            : 'S',
                                        style: GoogleFonts.outfit(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )
                                    : null,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Colors.white,
                                    size: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Row 2: Text Content (Full Width)
                Column(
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
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Welcome back, $userName',
                          style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        // Badge logic
                        if (_collegeInfo?['logo_url'] != null &&
                            _collegeInfo!['logo_url'].isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    _collegeInfo!['logo_url'],
                                    width: 20,
                                    height: 20,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.verified_rounded,
                                        color: Colors.green,
                                        size: 20,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified_rounded,
                                  color: Colors.green,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Student',
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ],
            )
          else
            // DESKTOP: Original Row Layout
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      if (Scaffold.maybeOf(context)?.hasDrawer ?? false)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: IconButton(
                            onPressed: () {
                              Scaffold.of(context).openDrawer();
                            },
                            icon: const Icon(Icons.menu_rounded, size: 28),
                          ),
                        ),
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
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text(
                                  'Welcome back, $userName',
                                  style: GoogleFonts.outfit(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (_collegeInfo?['logo_url'] != null &&
                                    _collegeInfo!['logo_url'].isNotEmpty) ...[
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Image.network(
                                            _collegeInfo!['logo_url'],
                                            width: 20,
                                            height: 20,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return const Icon(
                                                    Icons.verified_rounded,
                                                    color: Colors.green,
                                                    size: 20,
                                                  );
                                                },
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.verified_rounded,
                                          color: Colors.green,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ] else ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Student',
                                      style: GoogleFonts.outfit(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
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
                          const Icon(Icons.notifications_outlined, size: 28),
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
                    IconButton(
                      onPressed: _handleLogout,
                      icon: const Icon(Icons.logout_rounded, size: 24),
                      tooltip: 'Sign Out',
                    ),
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const StudentProfileScreenSimple(),
                          ),
                        );
                      },
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundImage:
                                _studentProfile?['profile_photo_url'] != null &&
                                    _studentProfile!['profile_photo_url']
                                        .isNotEmpty
                                ? NetworkImage(
                                    _studentProfile!['profile_photo_url'],
                                  )
                                : null,
                            backgroundColor: AppTheme.primaryColor,
                            child:
                                _studentProfile?['profile_photo_url'] == null ||
                                    _studentProfile!['profile_photo_url']
                                        .isEmpty
                                ? Text(
                                    userName.isNotEmpty
                                        ? userName[0].toUpperCase()
                                        : 'S',
                                    style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

          const SizedBox(height: 32),

          // Profile Completion Banner (if incomplete)
          if ((_studentProfile?['profile_completion'] ?? 0) < 100) ...[
            Container(
              padding: const EdgeInsets.all(24),
              margin: const EdgeInsets.only(bottom: 32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.primaryColor.withValues(alpha: 0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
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
                      Icons.person_rounded,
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
                          'Complete Your Profile',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Add skills, experience, and projects to boost your visibility.',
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
                      '${_studentProfile?['profile_completion'] ?? 30}%',
                      style: GoogleFonts.outfit(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Stats Cards (Dynamic Skill Score Engine)
          const DashboardStatsPanel(),
          const SizedBox(height: 32),

          const SizedBox(height: 32),

          // Main Panels
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 800) {
                // Mobile: Stack everything vertically
                return const Column(
                  children: [
                    SocialFeedPanel(),
                    SizedBox(height: 24),
                    UpcomingEventsPanel(),
                    SizedBox(height: 24),
                    QuickActionsPanel(),
                    SizedBox(height: 24),
                    RecentActivitiesPanel(),
                  ],
                );
              } else if (constraints.maxWidth < 1100) {
                // Tablet: Feed on top, others in row
                return const Column(
                  children: [
                    SocialFeedPanel(),
                    SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: UpcomingEventsPanel()),
                        SizedBox(width: 24),
                        Expanded(child: QuickActionsPanel()),
                      ],
                    ),
                    SizedBox(height: 24),
                    RecentActivitiesPanel(),
                  ],
                );
              } else {
                return const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Center Feed (LinkedIn Style)
                    Expanded(flex: 5, child: SocialFeedPanel()),
                    SizedBox(width: 24),
                    // Right Sidebar
                    Expanded(
                      flex: 3,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          QuickActionsPanel(),
                          SizedBox(height: 24),
                          RecentActivitiesPanel(), // Moved here as requested
                          SizedBox(height: 24),
                          UpcomingEventsPanel(),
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
  }
}
