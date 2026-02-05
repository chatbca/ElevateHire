import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/network_repository.dart';
import 'chat_screen.dart';
import 'network_profile_view.dart';

class NetworkScreen extends StatefulWidget {
  final VoidCallback? onBackPressed;
  const NetworkScreen({super.key, this.onBackPressed});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _repository = NetworkRepository();
  final _searchController = TextEditingController();

  // State
  bool _isLoading = true;
  List<Map<String, dynamic>> _myConversations = [];
  List<Map<String, dynamic>> _myConnections = [];
  List<Map<String, dynamic>> _pendingRequests = [];

  // Search State
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  String _searchError = '';

  // Desktop Split View State
  String? _activeChatUserId;
  Map<String, dynamic>? _activeChatUser;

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

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      var conversations = await _repository.getMyConversations();
      var connections = await _repository.getMyConnections();
      var requests = await _repository.getPendingRequests();

      // Enhance with college identity logic
      conversations = await _enhanceUsersWithCollegeIdentity(conversations);
      connections = await _enhanceUsersWithCollegeIdentity(connections);
      // Requests usually need this too if they are from colleges
      requests = await _enhanceUsersWithCollegeIdentity(requests);

      if (mounted) {
        setState(() {
          _myConversations = conversations;
          _myConnections = connections;
          _pendingRequests = requests;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<List<Map<String, dynamic>>> _enhanceUsersWithCollegeIdentity(
    List<Map<String, dynamic>> users,
  ) async {
    if (users.isEmpty) return users;

    final enhancedUsers = await Future.wait(
      users.map((user) async {
        final role = user['role'];
        if (role == 'college' || role == 'college_admin') {
          try {
            final userId =
                user['user_id'] ??
                user['requester_id'] ??
                user['id']; // Handle varied ID keys
            final response = await Supabase.instance.client
                .from('profiles')
                .select('organization:organizations(name, logo_url)')
                .eq('id', userId)
                .maybeSingle();

            if (response != null && response['organization'] != null) {
              final org = response['organization'];
              return {
                ...user,
                'full_name': org['name'] ?? user['full_name'],
                'avatar_url': org['logo_url'] ?? user['avatar_url'],
                'is_college_verified': true, // Optional marker
              };
            }
          } catch (e) {
            debugPrint('Error enhancing user $role: $e');
          }
        }
        return user;
      }),
    );

    return enhancedUsers;
  }

  Future<void> _handleSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    debugPrint('🔍 _handleSearch called with query: $query');
    setState(() {
      _isSearching = true;
      _searchError = '';
      _searchResults = [];
    });
    debugPrint('🔍 State set: isSearching=true, searchResults cleared');

    try {
      var results = await _repository.searchUsers(query);
      debugPrint('🔍 Got ${results.length} results from repository');
      results = await _enhanceUsersWithCollegeIdentity(results);
      debugPrint('🔍 Enhanced results: ${results.length} items');

      if (mounted) {
        debugPrint('🔍 Setting state with ${results.length} search results');
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
        debugPrint(
          '🔍 State updated: searchResults=${_searchResults.length}, isSearching=false',
        );
      }
    } catch (e) {
      debugPrint('🔍 Error in _handleSearch: $e');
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
        _handleSearch(); // Refresh search status
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _handleRequest(String connectionId, bool accept) async {
    try {
      if (accept) {
        await _repository.acceptConnectionRequest(connectionId);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Connection accepted!')));
      } else {
        await _repository.ignoreConnectionRequest(connectionId);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Request ignored.')));
      }
      _loadData();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // --- UI Building ---

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 900) {
            return _buildSplitLayout();
          } else {
            return _buildMobileLayout();
          }
        },
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: Colors.black87,
          ),
          onPressed: () {
            if (widget.onBackPressed != null) {
              widget.onBackPressed!();
            } else {
              Navigator.maybePop(context);
            }
          },
        ),
        title: Text(
          'My Network',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'Connections'),
            Tab(text: 'Messages'),
            Tab(text: 'Requests'),
            Tab(text: 'Search'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildConnectionsList(isMobile: true),
          _buildConversationsList(isMobile: true),
          _buildRequestsList(),
          _buildSearchTab(),
        ],
      ),
    );
  }

  Widget _buildSplitLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LEFT PANEL: Connections & Search (Flex 2)
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                          onPressed: () {
                            if (widget.onBackPressed != null) {
                              widget.onBackPressed!();
                            } else {
                              Navigator.maybePop(context);
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'My Network',
                          style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search people...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      onSubmitted: (_) => _handleSearch(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _isSearching || _searchResults.isNotEmpty
                    ? _buildSearchTab()
                    : _buildConnectionsGrid(),
              ),
            ],
          ),
        ),

        // RIGHT PANEL: Messages & Requests (Flex 1)
        Container(
          width: 400,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(left: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Column(
            children: [
              // Connection Requests Section (Always Visible)
              Container(
                height: _pendingRequests.isEmpty ? 60 : 250, // Compact if empty
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade100),
                  ),
                ),
                child: _pendingRequests.isEmpty
                    ? Center(
                        child: Text(
                          'No New Connection Requests',
                          style: GoogleFonts.outfit(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Connection Requests',
                                  style: GoogleFonts.outfit(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.red,
                                  child: Text(
                                    _pendingRequests.length.toString(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(child: _buildRequestsList()),
                        ],
                      ),
              ),
              Expanded(
                child: _activeChatUserId != null
                    ? _buildInlineChatWindow()
                    : _buildConversationsList(isMobile: false),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- Sub-Widgets ---

  Widget _buildConnectionsGrid() {
    if (_myConnections.isEmpty) {
      return _buildEmptyState(
        'No connections yet',
        'Connect with others!',
        Icons.people_outline,
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      child: GridView.builder(
        padding: const EdgeInsets.all(24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          childAspectRatio: 0.8,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: _myConnections.length,
        itemBuilder: (context, index) =>
            _buildConnectionCard(_myConnections[index]),
      ),
    );
  }

  Widget _buildConnectionsList({required bool isMobile}) {
    if (_myConnections.isEmpty) {
      return _buildEmptyState(
        'No connections yet',
        'Connect with others!',
        Icons.people_outline,
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _myConnections.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) =>
            _buildConnectionCard(_myConnections[index], isList: true),
      ),
    );
  }

  Widget _buildConnectionCard(
    Map<String, dynamic> user, {
    bool isList = false,
  }) {
    final name = user['full_name'] ?? 'Unknown Member';
    final avatar = user['avatar_url'];
    final role = user['role'] ?? 'Member';

    if (isList) {
      return ListTile(
        leading: CircleAvatar(
          backgroundImage: avatar != null ? NetworkImage(avatar) : null,
          child: avatar == null ? Text(name[0]) : null,
        ),
        title: Text(
          name,
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(role),
        trailing: IconButton(
          icon: const Icon(Icons.message_outlined),
          onPressed: () => _openChat(user),
        ),
        onTap: () => _openProfile(user),
      );
    }

    return InkWell(
      onTap: () => _openProfile(user),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundImage: avatar != null ? NetworkImage(avatar) : null,
              child: avatar == null
                  ? Text(name[0], style: const TextStyle(fontSize: 24))
                  : null,
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            Text(
              role,
              style: GoogleFonts.outfit(color: Colors.grey, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => _openChat(user),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              child: const Text('Message'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversationsList({required bool isMobile}) {
    if (_myConversations.isEmpty)
      return _buildEmptyState(
        'No messages',
        'Start a chat!',
        Icons.chat_bubble_outline,
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isMobile)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Messages',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  onPressed: _loadData,
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.separated(
              padding: isMobile ? const EdgeInsets.all(16) : EdgeInsets.zero,
              itemCount: _myConversations.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, color: Colors.grey.shade100),
              itemBuilder: (context, index) {
                final conversation = _myConversations[index];
                final name = conversation['full_name'] ?? 'Unknown';
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: conversation['avatar_url'] != null
                        ? NetworkImage(conversation['avatar_url'])
                        : null,
                    child: conversation['avatar_url'] == null
                        ? Text(name[0])
                        : null,
                  ),
                  title: Text(
                    name,
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Click to chat...',
                    style: GoogleFonts.outfit(fontSize: 12),
                  ),
                  onTap: () {
                    if (isMobile) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            targetUserId:
                                conversation['user_id'] ?? conversation['id'],
                            targetUserName: name,
                            targetUserAvatar: conversation['avatar_url'],
                          ),
                        ),
                      );
                    } else {
                      _openChat(conversation);
                    }
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRequestsList() {
    if (_pendingRequests.isEmpty)
      return _buildEmptyState(
        'No requests',
        'No new connection requests.',
        Icons.mail_outline,
      );

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _pendingRequests.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final request = _pendingRequests[index];
          final name = request['full_name'] ?? 'Unknown User';
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundImage: request['avatar_url'] != null
                      ? NetworkImage(request['avatar_url'])
                      : null,
                  child: request['avatar_url'] == null ? Text(name[0]) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        request['role'] ?? 'Student',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.check, color: Colors.green),
                  onPressed: () =>
                      _handleRequest(request['connection_id'], true),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () =>
                      _handleRequest(request['connection_id'], false),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchTab() {
    if (_isSearching) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_searchError.isNotEmpty) {
      return Center(
        child: Text(_searchError, style: const TextStyle(color: Colors.red)),
      );
    }
    return _searchResults.isEmpty
        ? _buildEmptyState(
            'No results',
            'Try searching for someone else.',
            Icons.search_off,
          )
        : ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _searchResults.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final user = _searchResults[index];
              return _buildSearchResultCard(user);
            },
          );
  }

  Widget _buildSearchResultCard(Map<String, dynamic> user) {
    final name = user['full_name'] ?? 'Unknown';
    final status = user['connection_status'] ?? 'none';

    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: CircleAvatar(
        backgroundImage: user['avatar_url'] != null
            ? NetworkImage(user['avatar_url'])
            : null,
        child: user['avatar_url'] == null ? Text(name[0]) : null,
      ),
      title: Text(name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      subtitle: Text(user['role'] ?? 'User'),
      trailing: status == 'connected'
          ? const Icon(Icons.check_circle, color: Colors.green)
          : status == 'pending'
          ? const Text('Pending', style: TextStyle(color: Colors.grey))
          : ElevatedButton(
              onPressed: () =>
                  _handleConnectFromSearch(user['user_id'] ?? user['id']),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Connect'),
            ),
      onTap: () => _openProfile(user),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          Text(subtitle, style: GoogleFonts.outfit(color: Colors.grey[400])),
        ],
      ),
    );
  }

  Widget _buildInlineChatWindow() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: Colors.white,
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _activeChatUserId = null),
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 16,
                backgroundImage: _activeChatUser?['avatar_url'] != null
                    ? NetworkImage(_activeChatUser!['avatar_url'])
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _activeChatUser?['full_name'] ?? 'Chat',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ChatScreen(
            targetUserId: _activeChatUserId!,
            targetUserName: _activeChatUser?['full_name'] ?? 'User',
            targetUserAvatar: _activeChatUser?['avatar_url'],
          ),
        ),
      ],
    );
  }

  void _openChat(Map<String, dynamic> user) {
    if (MediaQuery.of(context).size.width > 900) {
      if (mounted) {
        setState(() {
          _activeChatUserId = user['user_id'] ?? user['id'];
          _activeChatUser = user;
        });
      }
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            targetUserId: user['user_id'] ?? user['id'],
            targetUserName: user['full_name'] ?? 'User',
            targetUserAvatar: user['avatar_url'],
          ),
        ),
      );
    }
  }

  void _openProfile(Map<String, dynamic> user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NetworkProfileView(
          userId: user['user_id'] ?? user['id'],
          userName: user['full_name'] ?? 'User',
          userAvatar: user['avatar_url'],
          userRole: user['role'] ?? 'student',
        ),
      ),
    );
  }
}
