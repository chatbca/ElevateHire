import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';

class UpcomingEventsPanel extends ConsumerStatefulWidget {
  const UpcomingEventsPanel({super.key});

  @override
  ConsumerState<UpcomingEventsPanel> createState() =>
      _UpcomingEventsPanelState();
}

class _UpcomingEventsPanelState extends ConsumerState<UpcomingEventsPanel> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<Map<String, dynamic>> _events = [];

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Get user's org
      final profile = await _supabase
          .from('profiles')
          .select('organization_id')
          .eq('id', user.id)
          .single();
      final orgId = profile['organization_id'];

      if (orgId == null) {
        setState(() => _isLoading = false);
        return;
      }

      final response = await _supabase
          .from('announcements')
          .select()
          .eq('college_id', orgId)
          .eq('announcement_type', 'event')
          .eq('is_published', true)
          .order(
            'created_at',
            ascending: false,
          ) // Ideally check start date if exists
          .limit(3);

      if (mounted) {
        setState(() {
          _events = List<Map<String, dynamic>>.from(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading events: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Upcoming Events',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'View All',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_events.isEmpty)
            _buildEmptyState()
          else
            ..._events.map((event) => _buildEventItemFromData(event)),

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.calendar_today_rounded),
              label: const Text('View Calendar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
                side: BorderSide(color: AppTheme.primaryColor),
              ),
            ),
          ),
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
            Icon(Icons.event_busy_rounded, color: Colors.grey[300], size: 40),
            const SizedBox(height: 8),
            Text(
              'No upcoming events',
              style: GoogleFonts.outfit(color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventItemFromData(Map<String, dynamic> event) {
    // Announcements table fields: title, content, publish_at/created_at
    // No explicit 'location' or 'event_date' in announcements schema yet,
    // assuming content contains details or just use created_at/publish_at for now.
    // Or we rely on 'announcements' table not having strict event fields.
    // Ideally we'd parse content or add fields, but for now we map what we have.

    final title = event['title'] ?? 'Event';
    final description = event['content'] ?? 'No details';
    final date = event['publish_at'] != null
        ? DateFormat(
            'MMM d, h:mm a',
          ).format(DateTime.parse(event['publish_at']))
        : 'TBA';
    // const location = 'Campus'; // Placeholder as location not in schema

    return _buildEventItem(
      title,
      description,
      date,
      'Campus', // Placeholder
      Colors.blue,
    );
  }

  Widget _buildEventItem(
    String title,
    String description,
    String time,
    String location,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      time,
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.location_on_rounded,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      location,
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: Colors.grey[500],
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
}
