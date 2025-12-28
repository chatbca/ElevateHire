import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/theme/app_theme.dart';

class RecentActivitiesPanel extends ConsumerStatefulWidget {
  const RecentActivitiesPanel({super.key});

  @override
  ConsumerState<RecentActivitiesPanel> createState() =>
      _RecentActivitiesPanelState();
}

class _RecentActivitiesPanelState extends ConsumerState<RecentActivitiesPanel> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<Map<String, dynamic>> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final response = await _supabase
          .from('student_activity_logs')
          .select()
          .eq('student_id', user.id)
          .order('created_at', ascending: false)
          .limit(5);

      if (mounted) {
        setState(() {
          _activities = List<Map<String, dynamic>>.from(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading activities: $e');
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
              Text(
                'Recent Activities',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              TextButton(
                onPressed: () {}, // TODO: Navigate to full history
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
          else if (_activities.isEmpty)
            _buildEmptyState()
          else
            ..._activities.map((activity) {
              final type = activity['activity_type'] as String;
              final data = activity['activity_data'] as Map<String, dynamic>;
              final createdAt = DateTime.parse(activity['created_at']);

              return _buildActivityItemFromData(type, data, createdAt);
            }),

          const SizedBox(height: 16),
          Center(
            child: TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.history_rounded),
              label: const Text('View Activity History'),
              style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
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
            Icon(
              Icons.history_toggle_off_rounded,
              color: Colors.grey[300],
              size: 40,
            ),
            const SizedBox(height: 8),
            Text(
              'No recent activity',
              style: GoogleFonts.outfit(color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItemFromData(
    String type,
    Map<String, dynamic> data,
    DateTime createdAt,
  ) {
    String title = 'Activity';
    String description = 'Updated account';
    IconData icon = Icons.info_outline;
    Color color = Colors.grey;

    switch (type) {
      case 'profile_update':
        title = 'Profile Updated';
        description = 'You updated your ${data['field'] ?? 'profile'}';
        icon = Icons.person_outline_rounded;
        color = Colors.blue;
        break;
      case 'assessment_complete':
        title = 'Assessment Completed';
        description = '${data['title']} - Score: ${data['score']}%';
        icon = Icons.assignment_turned_in_rounded;
        color = Colors.green;
        break;
      case 'job_application':
        title = 'Job Application';
        description = 'Applied for ${data['job_title']} at ${data['company']}';
        icon = Icons.work_outline_rounded;
        color = Colors.orange;
        break;
      case 'certificate_upload':
        title = 'Certificate Uploaded';
        description = 'Uploaded ${data['certificate_name']}';
        icon = Icons.workspace_premium_rounded;
        color = Colors.purple;
        break;
      default:
        title = type.replaceAll('_', ' ').capitalize();
        description = data.toString();
    }

    return _buildActivityItem(
      title,
      description,
      icon,
      color,
      timeago.format(createdAt),
    );
  }

  Widget _buildActivityItem(
    String title,
    String description,
    IconData icon,
    Color color,
    String time,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  description,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            time,
            style: GoogleFonts.outfit(fontSize: 11, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
