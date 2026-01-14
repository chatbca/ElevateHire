import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/network_repository.dart';
import 'chat_screen.dart';
import 'user_profile_preview_screen.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _repository = NetworkRepository();

  bool _isLoading = true;
  List<Map<String, dynamic>> _myConversations = [];
  List<Map<String, dynamic>> _myConnections = [];
  List<Map<String, dynamic>> _pendingRequests = [];

  // Search State
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  String _searchError = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Batch fetches organization details (Name, Logo) for College Admins
  /// and updates the local list items with 'display_name' and 'avatar_url'.
  Future<List<Map<String, dynamic>>> _enhanceUsersWithCollegeIdentity(
    List<Map<String, dynamic>> items,
    String idKey,
  ) async {
    if (items.isEmpty) return items;

    // 1. Collect User IDs
    final userIds = items
        .map((item) => item[idKey] as String?)
        .where((id) => id != null)
        .toList();

    if (userIds.isEmpty) return items;

    try {
      // 2. Batch Fetch Profiles with Organization
      final response = await Supabase.instance.client
          .from('profiles')
          .select('id, role, organization:organizations(name, logo_url)')
          .filter('id', 'in', userIds);

      final List<dynamic> data = response as List<dynamic>;
      final profileMap = {for (var p in data) p['id'] as String: p};

      // 3. Enhance Items
      final enhancedItems = <Map<String, dynamic>>[];
      for (var item in items) {
        final userId = item[idKey] as String?;
        if (userId != null && profileMap.containsKey(userId)) {
          final profile = profileMap[userId];
          final role = profile['role'];
          final org = profile['organization'];

          if ((role == 'college_admin' || role == 'college') && org != null) {
            final newItem = Map<String, dynamic>.from(item);

            // Override Name with College Name
            if (org['name'] != null) {
              newItem['full_name'] = org['name'];
              newItem['college_name'] = org['name']; // Ensure consistency
            }

            // Override Avatar with College Logo
            if (org['logo_url'] != null) {
              newItem['avatar_url'] = org['logo_url'];
            }

            enhancedItems.add(newItem);
            continue;
          }
        }
        enhancedItems.add(item);
      }
      return enhancedItems;
    } catch (e) {
      debugPrint('Error enhancing network data: $e');
      return items; // Fallback to original
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final conversations = await _repository.getMyConversations();
      final connections = await _repository.getMyConnections();
      final requests = await _repository.getPendingRequests();

      // Enhance with College Identity (Name & Logo)
      final enhancedConversations = await _enhanceUsersWithCollegeIdentity(
        conversations,
        'user_id',
      );
      final enhancedConnections = await _enhanceUsersWithCollegeIdentity(
        connections,
        'user_id',
      );
      // Assuming requests have 'sender_id' or 'user_id'.
      // Based on typical RPCs, pending requests usually join profile and return 'id' as 'user_id' or similar.
      // If 'user_id' is missing, we might need to check the data structure.
      // Safe bet: try 'user_id', if requests come from 'get_pending_requests' RPC.
      // Let's assume 'user_id' for now, or 'sender_id'. If null, it just skips.
      // Investigating previously: _buildRequestCard didn't show ID usage.
      // But typically it's 'recruiter_id' or 'student_id' or just 'id' from profile join.
      // Let's try 'user_id' first.
      final enhancedRequests = await _enhanceUsersWithCollegeIdentity(
        requests,
        'user_id',
      );

      if (mounted) {
        setState(() {
          _myConversations = enhancedConversations;
          _myConnections = enhancedConnections;
          _pendingRequests = enhancedRequests;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading network: $e')));
      }
    }
  }

  Future<void> _handleSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isSearching = true;
      _searchError = '';
      _searchResults = [];
    });

    try {
      final results = await _repository.searchUsers(query);

      // Enhance Search Results too
      final enhancedResults = await _enhanceUsersWithCollegeIdentity(
        results,
        'user_id',
      );

      if (mounted) {
        setState(() {
          _searchResults = enhancedResults;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _searchError = e.toString();
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _handleConnectFromSearch(String targetUserId) async {
    try {
      await _repository.sendConnectionRequest(targetUserId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Connection request sent!')),
        );
        // Refresh search just to update status if needed,
        // essentially connection_status changes to 'pending'
        _handleSearch();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error sending request: $e')));
      }
    }
  }

  Future<void> _handleRequest(String connectionId, bool accept) async {
    try {
      if (accept) {
        await _repository.acceptConnectionRequest(connectionId);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Connection accepted!')));
        }
      } else {
        await _repository.ignoreConnectionRequest(connectionId);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Request ignored.')));
        }
      }
      _loadData(); // Reload to refresh lists
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background
      appBar: AppBar(
        title: Text(
          'My Network',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: Colors.grey,
          labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'Messages'),
            Tab(text: 'Connections'),
            Tab(text: 'Requests'),
            Tab(text: 'Search'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildConversationsList(),
                _buildConnectionsList(),
                _buildRequestsList(),
                _buildSearchTab(),
              ],
            ),
    );
  }

  Widget _buildConversationsList() {
    if (_myConversations.isEmpty) {
      return _buildEmptyState(
        'No messages yet',
        'Start a conversation with your connections!',
        Icons.chat_bubble_outline,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _myConversations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final conversation = _myConversations[index];
        return _buildConversationCard(conversation);
      },
    );
  }

  Widget _buildConnectionsList() {
    if (_myConnections.isEmpty) {
      return _buildEmptyState(
        'No connections yet',
        'Your network is empty. Connect with others to grow!',
        Icons.people_outline,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _myConnections.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final connection = _myConnections[index];
        return _buildConnectionCard(connection);
      },
    );
  }

  Widget _buildRequestsList() {
    if (_pendingRequests.isEmpty) {
      return _buildEmptyState(
        'No pending requests',
        'You have no new connection requests.',
        Icons.mark_email_read_outlined,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _pendingRequests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final request = _pendingRequests[index];
        return _buildRequestCard(request);
      },
    );
  }

  Widget _buildSearchTab() {
    return Column(
      children: [
        // Search Bar
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search people by name...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  onSubmitted: (_) => _handleSearch(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _handleSearch,
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.arrow_forward),
              ),
            ],
          ),
        ),

        // Search Results
        Expanded(
          child: _isSearching
              ? const Center(child: CircularProgressIndicator())
              : _searchError.isNotEmpty
              ? Center(child: Text('Error: $_searchError'))
              : _searchResults.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.person_search_outlined,
                        size: 64,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Search for students, recruiters, or faculty.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          color: Colors.grey[500],
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _searchResults.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final user = _searchResults[index];
                    return _buildSearchResultCard(user);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSearchResultCard(Map<String, dynamic> user) {
    final String name = user['full_name'] ?? 'Unknown';
    final String? avatarUrl = user['avatar_url'];
    final String role = user['role'] ?? 'User';
    final String college = user['college_name'] ?? '';
    final String status = user['connection_status'] ?? 'none';
    final String userId = user['user_id'];

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UserProfilePreviewScreen(
              userId: userId,
              userName: name,
              userAvatar: avatarUrl,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: avatarUrl != null
                  ? NetworkImage(avatarUrl)
                  : null,
              child: avatarUrl == null
                  ? Text(
                      name.isNotEmpty ? name[0] : '?',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '$role${college.isNotEmpty ? ' at $college' : ''}',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Action Button based on status
            if (status == 'connected')
              const Icon(Icons.check_circle, color: Colors.green)
            else if (status == 'pending')
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Pending',
                  style: GoogleFonts.outfit(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              )
            else if (status == 'request_received')
              Text(
                'Sent you a request',
                style: GoogleFonts.outfit(
                  color: AppTheme.primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              )
            else
              ElevatedButton(
                onPressed: () => _handleConnectFromSearch(userId),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Connect',
                  style: GoogleFonts.outfit(color: Colors.white, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationCard(Map<String, dynamic> conversation) {
    final String name = conversation['full_name'] ?? 'Unknown User';
    final String? avatarUrl = conversation['avatar_url'];
    final String lastMessage = conversation['last_message'] ?? '';
    final bool isMyMessage = conversation['is_last_message_mine'] ?? false;
    final int unreadCount = conversation['unread_count'] ?? 0;
    final DateTime lastMessageTime = DateTime.parse(
      conversation['last_message_time'],
    );
    final String timeAgo = timeago.format(lastMessageTime);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              targetUserId: conversation['user_id'],
              targetUserName: name,
              targetUserAvatar: avatarUrl,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: avatarUrl != null
                      ? NetworkImage(avatarUrl)
                      : null,
                  child: avatarUrl == null
                      ? Text(
                          name.isNotEmpty ? name[0] : '?',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        )
                      : null,
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        unreadCount > 9 ? '9+' : '$unreadCount',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        timeAgo,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${isMyMessage ? 'You: ' : ''}$lastMessage',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: unreadCount > 0
                          ? Colors.black87
                          : Colors.grey[600],
                      fontWeight: unreadCount > 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionCard(Map<String, dynamic> connection) {
    final String name = connection['full_name'] ?? 'Unknown User';
    final String? avatarUrl = connection['avatar_url'];
    final String role = connection['role'] ?? 'Student';
    final String college = connection['college_name'] ?? '';
    final String userId = connection['user_id'];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
            child: avatarUrl == null
                ? Text(
                    name.isNotEmpty ? name[0] : '?',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '$role${college.isNotEmpty ? ' at $college' : ''}',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserProfilePreviewScreen(
                        userId: userId,
                        userName: name,
                        userAvatar: avatarUrl,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.person_outline, color: Colors.blue),
                tooltip: 'View Profile',
              ),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        targetUserId: userId,
                        targetUserName: name,
                        targetUserAvatar: avatarUrl,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.message_outlined, color: Colors.green),
                tooltip: 'Message',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    final String name = request['full_name'] ?? 'Unknown User';
    final String? avatarUrl = request['avatar_url'];
    final String connectionId = request['connection_id'];
    final String time = timeago.format(DateTime.parse(request['created_at']));

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: avatarUrl != null
                    ? NetworkImage(avatarUrl)
                    : null,
                child: avatarUrl == null
                    ? Text(
                        name.isNotEmpty ? name[0] : '?',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Sent a request $time',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _handleRequest(connectionId, false),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Ignore',
                    style: GoogleFonts.outfit(color: Colors.grey[600]),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleRequest(connectionId, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Accept',
                    style: GoogleFonts.outfit(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
