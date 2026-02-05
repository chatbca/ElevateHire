import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../networking/data/network_repository.dart';
import '../../../networking/presentation/screens/network_screen.dart';
import '../../../networking/presentation/screens/chat_screen.dart';

class MessagingPreviewWidget extends ConsumerStatefulWidget {
  const MessagingPreviewWidget({super.key});

  @override
  ConsumerState<MessagingPreviewWidget> createState() =>
      _MessagingPreviewWidgetState();
}

class _MessagingPreviewWidgetState
    extends ConsumerState<MessagingPreviewWidget> {
  final _repository = NetworkRepository();
  bool _isLoading = true;
  List<Map<String, dynamic>> _conversations = [];

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    try {
      final data = await _repository.getMyConversations();

      // Enhance data with Organization Name for College Admins
      final enhancedData = <Map<String, dynamic>>[];

      for (var convo in data) {
        final userId = convo['user_id'];
        if (userId != null) {
          try {
            // Fetch profile to check role
            final profile = await Supabase.instance.client
                .from('profiles')
                .select('role, organization:organizations(name, logo_url)')
                .eq('id', userId)
                .single();

            final role = profile['role'] as String?;
            final orgData = profile['organization'];
            final orgName = orgData?['name'] as String?;
            final orgLogo = orgData?['logo_url'] as String?;

            if ((role == 'college_admin' || role == 'college') &&
                orgName != null) {
              // Replace/Append name with College Name
              convo = Map.of(convo); // make modifiable
              convo['display_name'] = orgName; // Use Org Name
              convo['is_college'] = true;

              // Use College Logo if available
              if (orgLogo != null) {
                convo['avatar_url'] = orgLogo;
              }
            } else {
              convo = Map.of(convo);
              convo['display_name'] = convo['full_name'];
            }
          } catch (e) {
            // fallback
            convo = Map.of(convo);
            convo['display_name'] = convo['full_name'];
          }
        }
        enhancedData.add(convo);
      }

      if (mounted) {
        setState(() {
          // Take only top 3 for preview
          _conversations = enhancedData.take(3).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading conversations: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A11CB).withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            const Color(0xFFF3F0FF), // Light Violet tint
          ],
        ),
        border: Border.all(
          color: const Color(0xFF6A11CB).withOpacity(0.1),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Messages',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3748),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const NetworkScreen(), // Opens Network Tab 0 (Messages)
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6A11CB).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: Color(0xFF6A11CB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_conversations.isEmpty)
            _buildEmptyState()
          else
            ..._conversations.map((c) => _buildConversationItem(c)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              size: 32,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 8),
            Text(
              'No new messages',
              style: GoogleFonts.outfit(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversationItem(Map<String, dynamic> conversation) {
    final bool isUnread = (conversation['unread_count'] ?? 0) > 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                targetUserId: conversation['user_id'],
                targetUserName: conversation['full_name'],
                targetUserAvatar: conversation['avatar_url'],
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isUnread
                  ? const Color(0xFF6A11CB).withOpacity(0.3)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundImage: conversation['avatar_url'] != null
                          ? NetworkImage(conversation['avatar_url'])
                          : null,
                      backgroundColor: const Color(0xFF6A11CB).withOpacity(0.1),
                      child: conversation['avatar_url'] == null
                          ? Text(
                              (conversation['full_name'] ?? '?')[0],
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF6A11CB),
                              ),
                            )
                          : null,
                    ),
                  ),
                  if (isUnread)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF416C),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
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
                    Text(
                      conversation['display_name'] ??
                          conversation['full_name'] ??
                          'Unknown',
                      style: GoogleFonts.outfit(
                        fontWeight: isUnread
                            ? FontWeight.w700
                            : FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF2D3748),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      conversation['last_message'] ?? '',
                      style: GoogleFonts.outfit(
                        color: isUnread
                            ? const Color(0xFF2D3748)
                            : Colors.grey[500],
                        fontSize: 12,
                        fontWeight: isUnread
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
      ),
    );
  }
}
