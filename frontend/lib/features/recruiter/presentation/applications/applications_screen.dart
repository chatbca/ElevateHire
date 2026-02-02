import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../hiring/applicant_detail_screen.dart';

class ApplicationsScreen extends ConsumerStatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  ConsumerState<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends ConsumerState<ApplicationsScreen> {
  List<Map<String, dynamic>> _applications = [];
  bool _isLoading = true;
  String _statusFilter = 'all';

  final List<Map<String, dynamic>> _statusFilters = [
    {'key': 'all', 'label': 'All', 'color': Colors.grey},
    {'key': 'applied', 'label': 'Applied', 'color': Colors.blue},
    {'key': 'shortlisted', 'label': 'Shortlisted', 'color': Colors.green},
    {'key': 'in_progress', 'label': 'In Progress', 'color': Colors.orange},
    {'key': 'selected', 'label': 'Selected', 'color': Colors.purple},
    {'key': 'rejected', 'label': 'Rejected', 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      // Get recruiter's jobs first
      final jobsResponse = await Supabase.instance.client
          .from('jobs')
          .select('id')
          .eq('posted_by', user.id);

      if (jobsResponse.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }

      final jobIds = jobsResponse.map((j) => j['id']).toList();

      // Get applications for those jobs
      final response = await Supabase.instance.client
          .from('job_applications')
          .select('*, jobs(title), profiles(full_name, email)')
          .inFilter('job_id', jobIds)
          .order('applied_at', ascending: false);

      setState(() {
        _applications = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading applications: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredApplications = _statusFilter == 'all'
        ? _applications
        : _applications.where((a) => a['status'] == _statusFilter).toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadApplications,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Job Applications',
                          style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // Stats summary
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_applications.length} Total',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Status Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _statusFilters.map((filter) {
                          final isSelected = _statusFilter == filter['key'];
                          final count = filter['key'] == 'all'
                              ? _applications.length
                              : _applications
                                    .where((a) => a['status'] == filter['key'])
                                    .length;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text('${filter['label']} ($count)'),
                              selected: isSelected,
                              onSelected: (_) {
                                setState(() => _statusFilter = filter['key']);
                              },
                              backgroundColor: Colors.white,
                              selectedColor: (filter['color'] as Color)
                                  .withOpacity(0.15),
                              labelStyle: GoogleFonts.outfit(
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: isSelected
                                    ? filter['color'] as Color
                                    : Colors.grey[700],
                              ),
                              side: BorderSide(
                                color: isSelected
                                    ? filter['color'] as Color
                                    : Colors.grey[300]!,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (filteredApplications.isEmpty)
                      Center(
                        child: Column(
                          children: [
                            const SizedBox(height: 64),
                            Icon(
                              Icons.assignment_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _statusFilter == 'all'
                                  ? 'No applications yet'
                                  : 'No ${_statusFilter} applications',
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredApplications.length,
                        itemBuilder: (context, index) {
                          final application = filteredApplications[index];
                          return _buildApplicationCard(application);
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildApplicationCard(Map<String, dynamic> application) {
    final status = application['status'] ?? 'applied';
    final statusColors = {
      'applied': Colors.blue,
      'shortlisted': Colors.green,
      'in_progress': Colors.orange,
      'selected': Colors.purple,
      'rejected': Colors.red,
      'on_hold': Colors.grey,
    };
    final statusColor = statusColors[status] ?? Colors.grey;

    final jobTitle = application['jobs']?['title'] ?? 'Unknown Job';
    final candidateName =
        application['profiles']?['full_name'] ?? 'Unknown Candidate';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      candidateName,
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Applied for: $jobTitle',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => _openApplicantDetail(application),
                icon: const Icon(Icons.visibility, size: 16),
                label: const Text('View Details'),
              ),
              const SizedBox(width: 8),
              if (application['current_round'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Round ${application['current_round']}',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _openApplicantDetail(Map<String, dynamic> application) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ApplicantDetailScreen(applicationId: application['id']),
      ),
    ).then((_) => _loadApplications());
  }
}
