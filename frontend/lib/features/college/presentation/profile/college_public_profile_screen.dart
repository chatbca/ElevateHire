import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart'; // For Analytics Charts
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/theme/app_theme.dart';
// Import Providers and Models
import '../../data/college_providers.dart';
import '../../domain/analytics_models.dart';

/// Public College Profile View - Displays college-focused profile for external users
class CollegePublicProfileScreen extends ConsumerStatefulWidget {
  final String userId; // Can be college_admin ID
  final String? organizationId; // Or directly the Org ID
  final String? userName;
  final String? userAvatar;

  const CollegePublicProfileScreen({
    super.key,
    this.userId = '',
    this.organizationId,
    this.userName,
    this.userAvatar,
  });

  @override
  ConsumerState<CollegePublicProfileScreen> createState() =>
      _CollegePublicProfileScreenState();
}

class _CollegePublicProfileScreenState
    extends ConsumerState<CollegePublicProfileScreen>
    with SingleTickerProviderStateMixin {
  final _client = Supabase.instance.client;
  bool _isLoading = true;
  String? _error;

  Map<String, dynamic>? _organization;
  List<Map<String, dynamic>> _posts = [];
  List<Map<String, dynamic>> _courses = [];
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _network = []; // Connected Recruiters

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadCollegeData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadCollegeData() async {
    if (mounted) setState(() => _isLoading = true);

    try {
      String? orgId = widget.organizationId;
      String? adminId = widget.userId.isNotEmpty ? widget.userId : null;

      // 1. Resolve Organization ID if missing
      if (orgId == null && adminId != null) {
        final profile = await _client
            .from('profiles')
            .select('organization_id')
            .eq('id', adminId)
            .maybeSingle();
        orgId = profile?['organization_id'];
      }

      if (orgId == null) {
        throw Exception('Organization not found');
      }

      // 2. Fetch Organization Details
      final orgData = await _client
          .from('organizations')
          .select('*')
          .eq('id', orgId)
          .single();

      _organization = orgData;

      // 3. Fetch Posts (Authored by any admin of this college)
      try {
        final postsData = await _client
            .from('posts')
            .select(
              '*, author:profiles!inner(organization_id, role, full_name, avatar_url)',
            )
            .eq('author.organization_id', orgId)
            .order('created_at', ascending: false)
            .limit(20);

        _posts = List<Map<String, dynamic>>.from(postsData);
      } catch (e) {
        debugPrint('Error fetching posts: $e');
      }

      // 4. Fetch Courses (Provider ID could be Org ID OR Admin ID)
      try {
        final admins = await _client
            .from('profiles')
            .select('id')
            .eq('organization_id', orgId)
            .inFilter('role', ['college_admin', 'admin']);

        final List<String> providerIds = (admins as List)
            .map((e) => e['id'] as String)
            .toList();
        providerIds.add(orgId); // Add Org ID itself as a provider

        if (providerIds.isNotEmpty) {
          final coursesData = await _client
              .from('learning_courses')
              .select('*')
              .inFilter('provider_id', providerIds)
              .eq('is_published', true) // Only published courses
              .order('created_at', ascending: false)
              .limit(20);
          _courses = List<Map<String, dynamic>>.from(coursesData);
        }
      } catch (e) {
        debugPrint('Error fetching courses: $e');
      }

      // 5. Fetch Students (Grid View Data)
      try {
        final studentsData = await _client
            .from('profiles')
            .select('*')
            .eq('organization_id', orgId)
            .eq('role', 'student')
            .order(
              'updated_at',
              ascending: false,
            ) // Latest updated first (likely usually active)
            .limit(50);
        _students = List<Map<String, dynamic>>.from(studentsData);
      } catch (e) {
        debugPrint('Error fetching students: $e');
      }

      // 6. Fetch Network (Recruiters)
      try {
        List<String> adminIds = [];
        if (widget.organizationId != null) {
          final admins = await _client
              .from('profiles')
              .select('id')
              .eq('organization_id', orgId);
          adminIds = (admins as List).map((e) => e['id'] as String).toList();
        } else if (adminId != null) {
          adminIds = [adminId];
        }

        if (adminIds.isNotEmpty) {
          final idsStr = adminIds.join(',');
          // Robust search: requester OR receiver could be an admin
          final connections = await _client
              .from('connections')
              .select('requester_id, receiver_id')
              .eq('status', 'accepted')
              .or('requester_id.in.($idsStr),receiver_id.in.($idsStr)');

          Set<String> connectedUserIds = {};
          for (var c in connections) {
            final req = c['requester_id'] as String;
            final rec = c['receiver_id'] as String;
            if (!adminIds.contains(req)) connectedUserIds.add(req);
            if (!adminIds.contains(rec)) connectedUserIds.add(rec);
          }

          if (connectedUserIds.isNotEmpty) {
            final networkData = await _client
                .from('profiles')
                .select('*, organizations(*)') // Join org
                .inFilter('id', connectedUserIds.toList())
                .eq('role', 'recruiter')
                .limit(50);
            _network = List<Map<String, dynamic>>.from(networkData);
          }
        }
      } catch (e) {
        debugPrint('Error fetching network: $e');
      }

      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _organization == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Failed to load profile: $_error')),
      );
    }

    // Pre-fetch analytics to pass to Network Tab
    final orgId = _organization!['id'];
    final analyticsAsync = ref.watch(collegeAnalyticsProvider(orgId));

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(),
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverAppBarDelegate(
              TabBar(
                controller: _tabController,
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: Colors.grey[600],
                indicatorColor: AppTheme.primaryColor,
                indicatorWeight: 3,
                labelStyle: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                tabs: const [
                  Tab(text: 'POSTS'),
                  Tab(text: 'COURSES'),
                  Tab(text: 'STUDENTS'),
                  Tab(text: 'NETWORK'),
                  Tab(text: 'ANALYTICS'),
                ],
              ),
            ),
          ),
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPostsTab(), // Compact 4-Column
                _buildCoursesTab(), // Colorful 4-Column
                _buildStudentsTab(), // Compact 5-Column
                _buildNetworkTab(
                  analyticsAsync.asData?.value,
                ), // Compact 3-Column
                _buildAnalyticsTab(analyticsAsync), // Standard Verified
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverHeader() {
    final org = _organization!;
    final bannerUrl = org['banner_url'];
    final logoUrl = org['logo_url'];
    final name = org['name'] ?? 'College Name';
    final tagline = org['tagline'] ?? '';
    final location = org['headquarters'] ?? 'Location Unknown';
    final website = org['website'];
    final bool hasTagline = tagline is String && tagline.isNotEmpty;

    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppTheme.primaryColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (bannerUrl != null)
              Image.network(
                bannerUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(decoration: AppTheme.gradientBackground),
              )
            else
              Container(decoration: AppTheme.gradientBackground),
            Container(color: Colors.black.withOpacity(0.5)),
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Row(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      image: logoUrl != null
                          ? DecorationImage(
                              image: NetworkImage(logoUrl),
                              fit: BoxFit.contain,
                            )
                          : null,
                    ),
                    child: logoUrl == null
                        ? const Icon(Icons.school, size: 40)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (hasTagline)
                          Text(
                            tagline,
                            style: GoogleFonts.outfit(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (location != 'Location Unknown')
                              _buildChip(location, Icons.location_on),
                            if (website != null)
                              _buildChip('Website', Icons.link),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.outfit(color: Colors.white, fontSize: 10),
          ),
        ],
      ),
    );
  }

  // --- TABS (Updated Design) ---

  Widget _buildPostsTab() {
    if (_posts.isEmpty) return _buildEmptyState('No updates.');

    // "Scaled Down" -> 4 columns, Square-ish aspect ratio to limit height
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.0, // Square cards
      ),
      itemCount: _posts.length,
      itemBuilder: (context, index) =>
          _buildCompactPostCard(_posts[index], index),
    );
  }

  Widget _buildCompactPostCard(Map<String, dynamic> post, int index) {
    final content = post['content'] ?? '';
    final images = post['image_urls'];
    DateTime date = DateTime.now();
    if (post['created_at'] != null) {
      date = DateTime.tryParse(post['created_at'].toString()) ?? DateTime.now();
    }

    String? imageUrl;
    if (images is List && images.isNotEmpty && images[0] is String) {
      imageUrl = images[0] as String;
    }

    // Text-Only Post: "Login Page Style"
    // Clean, Centered, Typographic
    if (imageUrl == null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.format_quote_rounded,
              color: AppTheme.primaryColor.withOpacity(0.2),
              size: 28,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: Text(
                  content,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w600,
                    fontSize: 13, // Scaled down font
                    color: Colors.black87,
                    height: 1.3,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              timeago.format(date),
              style: GoogleFonts.outfit(color: Colors.grey[400], fontSize: 10),
            ),
          ],
        ),
      );
    }

    // Image Post: Full bleed image with overlay gradient
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(imageUrl, fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                stops: const [0.6, 1.0],
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  timeago.format(date),
                  style: GoogleFonts.outfit(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoursesTab() {
    // ignore: unnecessary_null_comparison
    if (_courses == null || _courses.isEmpty)
      return _buildEmptyState('No courses available.');

    // 4 Columns, Square-ish (Compact)
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.9,
      ),
      itemCount: _courses.length,
      itemBuilder: (context, index) =>
          _buildColorfulCourseCard(_courses[index], index),
    );
  }

  Widget _buildColorfulCourseCard(Map<String, dynamic> course, int index) {
    // Palette from reference (Orange, Pink, etc.)
    final bgColors = [
      const Color(0xFFFFA726), // Orange
      const Color(0xFFEC407A), // Pink
      const Color(0xFFAB47BC), // Purple
      const Color(0xFF26A69A), // Teal
      const Color(0xFFEF5350), // Red
      const Color(0xFF42A5F5), // Blue
    ];
    final color = bgColors[index % bgColors.length];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20), // More rounded like reference
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Top Color Section (Reference: ~65% height)
          Expanded(
            flex: 65,
            child: Container(
              color: color,
              width: double.infinity,
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white.withOpacity(0.9),
                      size: 40,
                    ),
                  ),
                  Positioned(
                    right: -10,
                    bottom: -10,
                    child: Icon(
                      Icons.school,
                      size: 80,
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                  if (index % 3 == 0) // Dummy "Featured" tag
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'FEATURED',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Bottom White Section (Reference: ~35% height)
          Expanded(
            flex: 35,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Tag
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'COURSE',
                      style: GoogleFonts.outfit(
                        color: color,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    course['title'] ?? 'Course Title',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      height: 1.1,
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

  Widget _buildStudentsTab() {
    // ignore: unnecessary_null_comparison
    if (_students == null || _students.isEmpty)
      return _buildEmptyState('No public students.');

    // Super Compact: 5 columns
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.65, // Tall and narrow
      ),
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
        final avatar = student['avatar_url'];

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4),
            ],
          ),
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.grey[200],
                backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                child: avatar == null
                    ? Text(
                        (student['full_name'] ?? 'U')[0],
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              const SizedBox(height: 6),
              Text(
                student['full_name'] ?? 'Student',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                student['headline'] ?? 'Student',
                style: GoogleFonts.outfit(fontSize: 8, color: Colors.grey),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNetworkTab(CollegeAnalytics? analytics) {
    if (_network == null || _network.isEmpty)
      return _buildEmptyState('No public network.');

    final Map<String, int> companyHires = {};
    if (analytics != null && (analytics.topCompanies as dynamic) != null) {
      for (var c in analytics.topCompanies) {
        companyHires[c.companyName.toLowerCase()] = c.selections;
      }
    }

    // Condensed: 3 columns for Network
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: _network.length,
      itemBuilder: (context, index) {
        final recruiter = _network[index];
        final organizations = recruiter['organizations'];

        String companyName = 'Unknown Company';
        String? companyLogo;

        if (organizations != null && organizations is Map) {
          companyName = organizations['name'] ?? 'Company';
          companyLogo = organizations['logo_url'];
        }

        final int hiredCount = companyHires[companyName.toLowerCase()] ?? 0;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
            ],
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: companyLogo != null
                    ? Image.network(companyLogo, fit: BoxFit.contain)
                    : const Icon(Icons.business, size: 30, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                companyName,
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              if (hiredCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '$hiredCount Hires',
                    style: GoogleFonts.outfit(
                      fontSize: 8,
                      color: Colors.green[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else
                Text(
                  'Partner',
                  style: GoogleFonts.outfit(
                    fontSize: 9,
                    color: Colors.grey[500],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnalyticsTab(AsyncValue<CollegeAnalytics> analyticsAsync) {
    return analyticsAsync.when(
      data: (analytics) {
        try {
          return _BuildAnalyticsDashboard(analytics: analytics);
        } catch (e) {
          return Center(child: Text('Error displaying analytics: $e'));
        }
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: _buildEmptyState('Analytics unavailable')),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hourglass_empty, color: Colors.grey[300]),
          const SizedBox(height: 8),
          Text(msg, style: TextStyle(color: Colors.grey[400])),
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
    return Container(color: Colors.grey[50], child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}

// --- COPIED ANALYTICS WIDGETS (Safe Version) ---

class _BuildAnalyticsDashboard extends StatelessWidget {
  final CollegeAnalytics analytics;

  const _BuildAnalyticsDashboard({required this.analytics});

  static const Color navyBackground = Color(0xFF030712);
  static const Color cardBackground = Color(0xFF0F172A);
  static const Color orangeAccent = Color(0xFFFF6B2C);
  static const Color blueAccent = Color(0xFF6EC9F5);
  static const Color successGreen = Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: navyBackground,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Placement Performance',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            _buildMetricsGrid(),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: _SectionCard(
                    'Success Trends',
                    _buildEnrollmentTrendsChart(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _SectionCard('Top Recruiters', _buildTopCompaniesRecruitment()),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _MetricCard(
          'Placed Students',
          '${analytics.studentsSelected}',
          Icons.people,
          successGreen,
        ),
        _MetricCard(
          'Active Courses',
          '${analytics.totalCollegeCourses}',
          Icons.book,
          blueAccent,
        ),
        _MetricCard(
          'Mock Interviews',
          '${analytics.mockInterviewsTaken}',
          Icons.video_call,
          orangeAccent,
        ),
      ],
    );
  }

  Widget _buildEnrollmentTrendsChart() {
    final trends = analytics.enrollmentTrends;
    if ((trends as dynamic) == null || trends.isEmpty) {
      return Center(
        child: Text(
          'No data available',
          style: GoogleFonts.outfit(color: Colors.grey),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: trends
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
              barWidth: 3,
              belowBarData: BarAreaData(
                show: true,
                color: orangeAccent.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCompaniesRecruitment() {
    final companies = analytics.topCompanies;
    if ((companies as dynamic) == null || companies.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          'No placements yet',
          style: GoogleFonts.outfit(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: companies
          .take(5)
          .map(
            (c) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundImage: c.logoUrl != null
                        ? NetworkImage(c.logoUrl!)
                        : null,
                    child: c.logoUrl == null
                        ? const Icon(Icons.business, size: 16)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      c.companyName,
                      style: GoogleFonts.outfit(color: Colors.white),
                    ),
                  ),
                  Text(
                    '${c.selections} Hires',
                    style: GoogleFonts.outfit(
                      color: successGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard(this.title, this.child);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _BuildAnalyticsDashboard.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _MetricCard(this.title, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150, // Fixed width
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _BuildAnalyticsDashboard.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.outfit(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
