import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import 'chat_screen.dart'; // Added import

import 'package:fl_chart/fl_chart.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../features/student/data/student_analytics_repository.dart';
import '../../../../features/networking/data/network_repository.dart';

class NetworkProfileView extends ConsumerStatefulWidget {
  final String userId;
  final String userName;
  final String? userAvatar;
  final String userRole; // 'student' or 'college'

  const NetworkProfileView({
    super.key,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.userRole,
  });

  @override
  ConsumerState<NetworkProfileView> createState() => _NetworkProfileViewState();
}

class _NetworkProfileViewState extends ConsumerState<NetworkProfileView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _supabase = Supabase.instance.client;

  // Display Variables
  String _displayName = '';
  String? _displayAvatar;
  String? _displayHeadline;
  String? _organizationId; // For colleges

  // State Variables
  bool _isLoading = true;
  Map<String, dynamic>? _profileData;
  int _connectionCount = 0;

  // Data Holders
  List<Map<String, dynamic>> _posts = [];
  List<Map<String, dynamic>> _projects = [];
  // For Colleges
  List<Map<String, dynamic>> _events = [];
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _filteredStudents = [];
  final TextEditingController _searchController = TextEditingController();

  // Analytics Data
  List<Map<String, dynamic>> _skills = [];
  List<Map<String, dynamic>> _courses = [];
  List<Map<String, dynamic>> _aptitude = [];
  List<Map<String, dynamic>> _interviews = [];
  Map<String, dynamic> _studentStats = {};

  @override
  void initState() {
    super.initState();
    _displayName = widget.userName;
    _searchController.addListener(_filterStudents);
    _displayAvatar = widget.userAvatar;
    _setupTabs();
    _loadProfileData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterStudents() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredStudents = List.from(_students);
      } else {
        _filteredStudents = _students.where((student) {
          final name = (student['full_name'] ?? '').toString().toLowerCase();
          final email = (student['email'] ?? '').toString().toLowerCase();
          return name.contains(query) || email.contains(query);
        }).toList();
      }
    });
  }

  void _setupTabs() {
    // Define tabs based on role
    // treat college_admin same as college
    final isCollege =
        widget.userRole == 'college' || widget.userRole == 'college_admin';
    int tabCount = isCollege ? 4 : 5;

    _tabController = TabController(length: tabCount, vsync: this);
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);
    try {
      // 1. Fetch Basic Profile Details
      // Don't join immediately to avoid errors if relationship is broken
      final profileResponse = await _supabase
          .from('profiles')
          .select()
          .eq('id', widget.userId)
          .single();

      _profileData = profileResponse;

      if (mounted) {
        setState(() {
          _displayHeadline = _profileData?['headline'];
          // ALWAYS overwrite name/avatar from fresh DB data if available
          if (_profileData?['full_name'] != null &&
              (_profileData?['full_name'] as String).isNotEmpty) {
            _displayName = _profileData!['full_name'];
          }
          // Use profile_photo_url if available, fallback to avatar_url
          final String? photoUrl =
              _profileData?['profile_photo_url'] ?? _profileData?['avatar_url'];

          if (photoUrl != null && photoUrl.isNotEmpty) {
            _displayAvatar = photoUrl;
            // Evict cache to ensure fresh image
            if (_displayAvatar != null) {
              NetworkImage(_displayAvatar!).evict();
              // Force reload by appending timestamp if not already present
              if (!_displayAvatar!.contains('?')) {
                _displayAvatar =
                    '$_displayAvatar?t=${DateTime.now().millisecondsSinceEpoch}';
              }
            }
          }
        });
      }

      // 2. Organization Details (if College)
      final role = _profileData?['role'] ?? widget.userRole;
      final orgId = _profileData?['organization_id'];

      if ((role == 'college' || role == 'college_admin') && orgId != null) {
        try {
          final orgResponse = await _supabase
              .from('organizations')
              .select('id, name, logo_url, description')
              .eq('id', orgId)
              .maybeSingle();

          if (orgResponse != null && mounted) {
            setState(() {
              _organizationId = orgResponse['id'];
              _displayName = orgResponse['name'] ?? _displayName;
              _displayAvatar = orgResponse['logo_url'] ?? _displayAvatar;
              _displayHeadline = orgResponse['description'] ?? _displayHeadline;
            });
          }
        } catch (e) {
          debugPrint('Error fetching organization: $e');
        }
      }

      // 3. Fetch Connection Count (Safe - avoids HEAD 400)
      try {
        final connectionsResponse = await _supabase
            .from('connections')
            .select('id')
            .eq('status', 'accepted')
            .or(
              'requester_id.eq.${widget.userId},receiver_id.eq.${widget.userId}',
            );

        if (mounted)
          setState(
            () => _connectionCount = (connectionsResponse as List).length,
          );
      } catch (e) {
        debugPrint('Error fetching connection count: $e');
      }

      // 4. Fetch Posts (Safe)
      try {
        final postsResponse = await _supabase
            .from('posts')
            .select('*, author:profiles(*)')
            .eq('author_id', widget.userId)
            .order('created_at', ascending: false);

        if (mounted)
          setState(
            () => _posts = List<Map<String, dynamic>>.from(postsResponse),
          );
      } catch (e) {
        debugPrint('Error fetching posts: $e');
      }

      // 5. Fetch Role Specific Data
      if (role == 'student') {
        try {
          // Explicitly selecting fields to ensure we get what we expect
          final projectsResponse = await _supabase
              .from('student_projects')
              .select('*')
              .eq('student_id', widget.userId);
          // Removed .eq('posted_to_feed', true) to show ALL projects on profile

          if (mounted)
            setState(
              () =>
                  _projects = List<Map<String, dynamic>>.from(projectsResponse),
            );
        } catch (e) {
          debugPrint('Error fetching projects: $e');
        }
      } else if ((role == 'college' || role == 'college_admin') &&
          _organizationId != null) {
        // Fetch Events
        try {
          final eventsResponse = await _supabase
              .from('events')
              .select()
              .eq('college_id', _organizationId!)
              .order('created_at', ascending: false);
          if (mounted)
            setState(
              () => _events = List<Map<String, dynamic>>.from(eventsResponse),
            );
        } catch (e) {
          debugPrint('Error fetching events: $e');
        }

        // Fetch Students
        try {
          final studentsResponse = await _supabase
              .from('profiles')
              .select('*, profile_photo_url')
              .eq('organization_id', _organizationId!)
              .eq('role', 'student')
              .limit(50);
          if (mounted)
            setState(() {
              _students = List<Map<String, dynamic>>.from(studentsResponse);
              _filteredStudents = List<Map<String, dynamic>>.from(
                studentsResponse,
              );
            });
        } catch (e) {
          debugPrint('Error fetching students: $e');
        }
      }

      // 6. Fetch Full Analytics (for Student)
      if (role == 'student') {
        try {
          final analyticsRepo = ref.read(studentAnalyticsRepositoryProvider);

          final skillsFuture = analyticsRepo.getSkillScores(widget.userId);
          final coursesFuture = analyticsRepo.getCourseProgress(widget.userId);
          final aptitudeFuture = analyticsRepo.getAptitudeAttempts(
            widget.userId,
          );
          final interviewsFuture = analyticsRepo.getMockInterviewAttempts(
            widget.userId,
          );
          final statsFuture = _supabase
              .from('student_stats')
              .select('skill_score')
              .eq('student_id', widget.userId)
              .maybeSingle();

          final results = await Future.wait([
            skillsFuture.then((v) => v as dynamic),
            coursesFuture.then((v) => v as dynamic),
            aptitudeFuture.then((v) => v as dynamic),
            interviewsFuture.then((v) => v as dynamic),
            statsFuture.then((v) => v as dynamic),
          ]);

          if (mounted) {
            setState(() {
              _skills = results[0] as List<Map<String, dynamic>>;
              _courses = results[1] as List<Map<String, dynamic>>;
              _aptitude = results[2] as List<Map<String, dynamic>>;
              _interviews = results[3] as List<Map<String, dynamic>>;
              _studentStats = results[4] as Map<String, dynamic>? ?? {};
            });
          }
        } catch (e) {
          debugPrint('Error fetching analytics: $e');
        }
      }
    } catch (e) {
      debugPrint('Critical Error loading profile main: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCollege =
        widget.userRole == 'college' || widget.userRole == 'college_admin';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isCollege ? 'College Profile' : 'Student Profile',
          style: GoogleFonts.outfit(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(child: _buildProfileHeader()),
                  SliverPersistentHeader(
                    delegate: _SliverAppBarDelegate(
                      TabBar(
                        controller: _tabController,
                        labelColor: AppTheme.primaryColor,
                        unselectedLabelColor: Colors.grey,
                        labelStyle: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                        ),
                        isScrollable: true,
                        indicatorColor: AppTheme.primaryColor,
                        tabs: !isCollege
                            ? const [
                                Tab(text: 'Projects'),
                                Tab(text: 'Posts'),
                                Tab(text: 'Skills'),
                                Tab(text: 'Certificates'),
                                Tab(text: 'About'),
                              ]
                            : const [
                                Tab(text: 'Posts'),
                                Tab(text: 'Events'),
                                Tab(text: 'Students'), // Changed from Courses
                                Tab(text: 'About'),
                              ],
                      ),
                    ),
                    pinned: true,
                  ),
                ];
              },
              body: TabBarView(
                controller: _tabController,
                children: !isCollege
                    ? [
                        _buildProjectsTab(),
                        _buildFeedTab(),
                        _buildSkillsTab(),
                        _buildCertificatesTab(),
                        _buildAboutTab(),
                      ]
                    : [
                        _buildFeedTab(),
                        _buildEventsTab(), // Implement this
                        _buildStudentsTab(), // Implement this
                        _buildAboutTab(),
                      ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Avatar
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.primaryColor.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: CircleAvatar(
              key: _displayAvatar != null ? ValueKey(_displayAvatar) : null,
              radius: 50,
              backgroundImage: _displayAvatar != null
                  ? NetworkImage(_displayAvatar!)
                  : null,
              child: _displayAvatar == null
                  ? Text(
                      _displayName.isNotEmpty ? _displayName[0] : '?',
                      style: GoogleFonts.outfit(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          // Name
          Text(
            _displayName,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          // Role/Tagline
          if (_displayHeadline != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                _displayHeadline!,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ),

          const SizedBox(height: 24),

          // Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('Connections', '$_connectionCount'), // Real count
              // Removed Views
              if (!(widget.userRole == 'college' ||
                  widget.userRole == 'college_admin'))
                _buildStatItem('Projects', _projects.length.toString()),
            ],
          ),

          const SizedBox(height: 24),

          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () {}, // Already connected logic to be handled
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Connected'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        targetUserId: widget.userId,
                        targetUserName: widget.userName,
                        targetUserAvatar: widget.userAvatar,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.message_rounded, size: 18),
                label: const Text('Message'),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildProjectsTab() {
    if (_projects.isEmpty) {
      return _buildEmptyState(
        'No projects yet',
        'This user hasn\'t posted any projects.',
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 280, // Responsive grid
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.8, // Aspect ratio for card
      ),
      itemCount: _projects.length,
      itemBuilder: (context, index) {
        final project = _projects[index];
        final hasMedia =
            project['media_urls'] != null &&
            (project['media_urls'] as List).isNotEmpty;
        final imageUrl = hasMedia
            ? (project['media_urls'] as List).first
            : null;

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  color: Colors.grey[100],
                  child: hasMedia
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => const Center(
                            child: Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.folder_open_rounded,
                            size: 40,
                            color: Colors.grey[300],
                          ),
                        ),
                ),
              ),
              // Content Section
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project['title'] ?? 'Untitled',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        project['description'] ?? '',
                        style: GoogleFonts.outfit(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeedTab() {
    if (_posts.isEmpty) {
      return _buildEmptyState(
        'No posts yet',
        'User hasn\'t posted anything recently.',
      );
    }

    // Instagram-like Grid
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        childAspectRatio: 1.0,
      ),
      itemCount: _posts.length,
      itemBuilder: (context, index) {
        final post = _posts[index];
        final hasImages =
            post['image_urls'] != null &&
            (post['image_urls'] as List).isNotEmpty;
        final imageUrl = hasImages ? (post['image_urls'] as List).first : null;

        return InkWell(
          onTap: () => _showPostDetails(post),
          child: Container(
            color: Colors.grey[100],
            child: hasImages
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => const Center(
                      child: Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  )
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        post['content'] ?? '',
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(fontSize: 12),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  void _showPostDetails(Map<String, dynamic> post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8, // Start nearly full screen
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(0),
                  children: [
                    _buildPostCard(post), // Reuse existing card widget
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventsTab() {
    if (_events.isEmpty) {
      return _buildEmptyState('No events', 'No upcoming events.');
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 400,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.8, // Rectangular cards
      ),
      itemCount: _events.length,
      itemBuilder: (context, index) {
        final event = _events[index];
        final date = event['event_date'] != null
            ? DateTime.parse(event['event_date'])
            : DateTime.now();

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              // Navigation to event details could go here
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Date Box
                  Container(
                    width: 60,
                    height: 70,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${date.day}',
                          style: GoogleFonts.outfit(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        Text(
                          _getMonthStr(date.month),
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          event['title'] ?? 'Untitled Event',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              timeago.format(date, allowFromNow: true),
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            event['status']?.toString().toUpperCase() ??
                                'UPCOMING',
                            style: GoogleFonts.outfit(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStudentsTab() {
    return Column(
      children: [
        // College Statistics Section
        if (_students.isNotEmpty)
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor.withOpacity(0.1),
                  AppTheme.primaryColor.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'College Overview',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total Students',
                        '${_students.length}',
                        Icons.people_rounded,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Connections',
                        '$_connectionCount',
                        Icons.link_rounded,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

        // Search Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search students by name or email...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.primaryColor),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
        ),

        // Results
        Expanded(
          child: _filteredStudents.isEmpty
              ? _buildEmptyState(
                  'No students found',
                  _students.isEmpty
                      ? 'College has no visible students.'
                      : 'No students match your search.',
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 250,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.65, // Adjusted for analytics badges
                  ),
                  itemCount: _filteredStudents.length,
                  itemBuilder: (context, index) {
                    final student = _filteredStudents[index];
                    final name = student['full_name'] ?? 'Student';
                    final headline =
                        student['headline'] ?? 'Seeking Opportunities';
                    // Prioritize profile_photo_url
                    final avatar =
                        student['profile_photo_url'] ?? student['avatar_url'];
                    final studentId = student['id'];

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 35,
                              backgroundColor: AppTheme.primaryColor
                                  .withOpacity(0.1),
                              backgroundImage:
                                  avatar != null &&
                                      (avatar as String).isNotEmpty
                                  ? NetworkImage(avatar)
                                  : null,
                              child:
                                  avatar == null || (avatar as String).isEmpty
                                  ? Text(
                                      name.isNotEmpty ? name[0] : '?',
                                      style: GoogleFonts.outfit(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              headline,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Analytics Badges
                            FutureBuilder<Map<String, dynamic>>(
                              future: _fetchStudentQuickStats(studentId),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  final stats = snapshot.data!;
                                  return Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 4,
                                    runSpacing: 4,
                                    children: [
                                      if (stats['skill_score'] != null)
                                        _buildAnalyticsBadge(
                                          Icons.star_rounded,
                                          '${stats['skill_score']}',
                                          Colors.amber,
                                        ),
                                      if (stats['certificates'] != null &&
                                          stats['certificates'] > 0)
                                        _buildAnalyticsBadge(
                                          Icons.workspace_premium_rounded,
                                          '${stats['certificates']}',
                                          Colors.purple,
                                        ),
                                      if (stats['projects'] != null &&
                                          stats['projects'] > 0)
                                        _buildAnalyticsBadge(
                                          Icons.folder_rounded,
                                          '${stats['projects']}',
                                          Colors.blue,
                                        ),
                                    ],
                                  );
                                }
                                return const SizedBox(height: 20);
                              },
                            ),

                            const Spacer(),
                            // Action Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                // Connect Button (Icon Only)
                                InkWell(
                                  onTap: () async {
                                    if (studentId != null) {
                                      try {
                                        // Just instantiate repo directly for now as per pattern
                                        await NetworkRepository()
                                            .sendConnectionRequest(studentId);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Connection request sent to $name',
                                              ),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Failed to send request: $e',
                                              ),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      }
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(50),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor.withOpacity(
                                        0.1,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.person_add_rounded,
                                      size: 20,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ),
                                // Message Button (Icon Only)
                                InkWell(
                                  onTap: () {
                                    // Navigate to chat
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Opening chat...'),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(50),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.message_rounded,
                                      size: 20,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ),
                                // View Profile Button
                                InkWell(
                                  onTap: () {
                                    if (studentId != null) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => NetworkProfileView(
                                            userId: studentId,
                                            userName: name,
                                            userAvatar: avatar,
                                            userRole: 'student',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(50),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 20,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // Helper method to build stat cards for college overview
  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.outfit(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to build analytics badges
  Widget _buildAnalyticsBadge(IconData icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Fetch quick stats for a student
  Future<Map<String, dynamic>> _fetchStudentQuickStats(
    String? studentId,
  ) async {
    if (studentId == null) return {};

    try {
      // Fetch skill score
      final statsResponse = await _supabase
          .from('student_stats')
          .select('skill_score')
          .eq('student_id', studentId)
          .maybeSingle();

      // Fetch certificate count
      final certResponse = await _supabase
          .from('certificates')
          .select('id')
          .eq('student_id', studentId)
          .eq('status', 'college_verified');

      // Fetch project count
      final projectResponse = await _supabase
          .from('student_projects')
          .select('id')
          .eq('student_id', studentId);

      return {
        'skill_score': statsResponse?['skill_score'],
        'certificates': (certResponse as List).length,
        'projects': (projectResponse as List).length,
      };
    } catch (e) {
      debugPrint('Error fetching student stats: $e');
      return {};
    }
  }

  String _getMonthStr(int month) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return months[month - 1];
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundImage: _displayAvatar != null
                      ? NetworkImage(_displayAvatar!)
                      : null,
                  child: _displayAvatar == null
                      ? const Icon(Icons.person, size: 16)
                      : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayName,
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      timeago.format(DateTime.parse(post['created_at'])),
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Image
          if (post['image_urls'] != null &&
              (post['image_urls'] as List).isNotEmpty)
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage((post['image_urls'] as List).first),
                  fit: BoxFit.cover,
                ),
              ),
            ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              post['content'] ?? '',
              style: GoogleFonts.outfit(fontSize: 14, height: 1.4),
            ),
          ),

          // Actions
          const Divider(height: 1),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(
                  Icons.thumb_up_outlined,
                  size: 18,
                  color: Colors.grey,
                ),
                label: Text(
                  'Like',
                  style: GoogleFonts.outfit(color: Colors.grey),
                ),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(
                  Icons.comment_outlined,
                  size: 18,
                  color: Colors.grey,
                ),
                label: Text(
                  'Comment',
                  style: GoogleFonts.outfit(color: Colors.grey),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- ANALYTICS DASHBOARD (Replaces simple Skills Tab) ---
  Widget _buildSkillsTab() {
    if (_skills.isEmpty && _courses.isEmpty && _aptitude.isEmpty) {
      return _buildEmptyState(
        'No stats yet',
        'This student has no analytics data.',
      );
    }

    final overallSkillScore = _studentStats['skill_score'] ?? 0;

    // Calculate Stats
    final coursesEnrolled = _courses.length;
    final coursesCompleted = _courses
        .where(
          (c) =>
              c['is_completed'] == true ||
              (c['progress_percent'] as num?)?.toDouble() == 100.0,
        )
        .length;
    final coursesInProgress = coursesEnrolled - coursesCompleted;

    final interviewsTaken = _interviews.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Overall Score & Tests
          Row(
            children: [
              Expanded(
                child: _buildGradientStatCard(
                  'Overall Score',
                  '$overallSkillScore%',
                  Icons.auto_graph_rounded,
                  [Colors.green, Colors.lightGreen],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGradientStatCard(
                  'Tests Taken',
                  '${_aptitude.length}',
                  Icons.quiz_rounded,
                  [Colors.blue, Colors.lightBlueAccent],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 2. Courses & Interviews
          Row(
            children: [
              Expanded(
                child: _buildGradientStatCard(
                  'Courses',
                  '$coursesCompleted/$coursesEnrolled',
                  Icons.school_rounded,
                  [Colors.purple, Colors.purpleAccent],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGradientStatCard(
                  'Mock Interviews',
                  '$interviewsTaken',
                  Icons.video_call_rounded,
                  [Colors.orange, Colors.deepOrangeAccent],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 3. Radar Chart (Skills)
          if (_skills.isNotEmpty) ...[
            Text(
              'Skill Proficiency',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 300,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: RadarChart(
                RadarChartData(
                  radarShape: RadarShape.polygon,
                  tickCount: 5,
                  ticksTextStyle: GoogleFonts.outfit(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                  radarBorderData: const BorderSide(color: Colors.blueGrey),
                  gridBorderData: BorderSide(color: Colors.grey.shade200),
                  tickBorderData: BorderSide(color: Colors.grey.shade300),
                  getTitle: (index, angle) {
                    if (index >= _skills.length)
                      return const RadarChartTitle(text: '');
                    // Safe access to skill name
                    final s = _skills[index];
                    // Handle join structure differences
                    final name =
                        s['skill_name'] ??
                        (s['skills_database'] != null
                            ? s['skills_database']['name']
                            : 'Skill');
                    return RadarChartTitle(text: name ?? '', angle: angle);
                  },
                  dataSets: [
                    RadarDataSet(
                      fillColor: AppTheme.primaryColor.withOpacity(0.2),
                      borderColor: AppTheme.primaryColor,
                      borderWidth: 2,
                      entryRadius: 3,
                      dataEntries: _skills.map((s) {
                        double val =
                            (s['current_score'] as num?)?.toDouble() ?? 0.0;
                        if (val > 10) val = val / 10; // Normalize if needed
                        return RadarEntry(value: val);
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // 4. Course Progress Pie Chart
          if (_courses.isNotEmpty) ...[
            Text(
              'Course Progress',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 220,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: [
                          if (coursesCompleted > 0)
                            PieChartSectionData(
                              value: coursesCompleted.toDouble(),
                              color: Colors.green,
                              title: '$coursesCompleted',
                              radius: 50,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          if (coursesInProgress > 0)
                            PieChartSectionData(
                              value: coursesInProgress.toDouble(),
                              color: Colors.orange,
                              title: '$coursesInProgress',
                              radius: 50,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLegendItem(
                          Colors.green,
                          'Completed',
                          '$coursesCompleted',
                        ),
                        const SizedBox(height: 8),
                        _buildLegendItem(
                          Colors.orange,
                          'In Progress',
                          '$coursesInProgress',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildGradientStatCard(
    String title,
    String value,
    IconData icon,
    List<Color> colors,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.last.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, String value) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey[600]),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildCertificatesTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchCertificates(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _buildEmptyState('Error', 'Failed to load certifications');
        }

        final certificates = snapshot.data ?? [];

        if (certificates.isEmpty) {
          return _buildEmptyState(
            'No certificates',
            'No certifications added.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: certificates.length,
          itemBuilder: (context, index) {
            final cert = certificates[index];
            return _buildCertificateCard(cert);
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _fetchCertificates() async {
    try {
      final response = await _supabase
          .from('student_certifications')
          .select('''
            *,
            certification_providers!left(name, logo_url)
          ''')
          .eq('student_id', widget.userId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching certificates: $e');
      return [];
    }
  }

  Widget _buildCertificateCard(Map<String, dynamic> cert) {
    final certName = cert['certificate_name'] ?? 'Unknown Certificate';
    final status = cert['validation_status'] ?? 'pending';
    final provider = cert['certification_providers'];
    final providerName = provider?['name'] ?? 'Unknown Provider';
    final issueDate = cert['issue_date'];
    final certUrl = cert['certificate_file_url'] ?? cert['certificate_url'];

    Color statusColor;
    switch (status) {
      case 'validated':
      case 'college_verified':
        statusColor = Colors.green;
        break;
      case 'pending':
        statusColor = Colors.orange;
        break;
      case 'rejected':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: certUrl != null && certUrl.isNotEmpty
            ? () async {
                try {
                  final url = Uri.parse(certUrl);
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                } catch (e) {
                  // Silent fail for profile view
                }
              }
            : null,
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.workspace_premium_rounded, color: statusColor),
        ),
        title: Text(
          certName,
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Issued by: $providerName',
              style: GoogleFonts.outfit(fontSize: 12),
            ),
            if (issueDate != null)
              Text(
                'Date: ${_formatDate(issueDate)}',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  color: Colors.grey[600],
                ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getStatusLabel(status),
                style: GoogleFonts.outfit(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ),
            if (certUrl != null && certUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.launch_rounded,
                  size: 20,
                  color: Colors.grey[600],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'validated':
        return 'VERIFIED';
      case 'college_verified':
        return 'VERIFIED';
      case 'pending':
        return 'PENDING';
      case 'rejected':
        return 'REJECTED';
      default:
        return status.toUpperCase();
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  Widget _buildAboutTab() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Text(
        _profileData?['bio'] ?? 'No bio available.',
        style: GoogleFonts.outfit(
          fontSize: 16,
          height: 1.5,
          color: Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_rounded, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          Text(message, style: GoogleFonts.outfit(color: Colors.grey[500])),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.white, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
