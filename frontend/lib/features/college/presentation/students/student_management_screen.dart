import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/theme/app_theme.dart';
import 'widgets/student_card.dart';
import 'widgets/student_stats_panel.dart';
import 'widgets/bulk_actions_panel.dart';
import 'widgets/invite_students_dialog.dart';
import 'widgets/student_filters_panel.dart';
import 'widgets/bulk_message_dialog.dart';
import '../../data/college_providers.dart';
import '../verification/certificate_verification_screen.dart';

class StudentManagementScreen extends ConsumerStatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  ConsumerState<StudentManagementScreen> createState() =>
      _StudentManagementScreenState();
}

class _StudentManagementScreenState
    extends ConsumerState<StudentManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  // Enhanced state management
  String _searchQuery = '';
  String _selectedDepartment = 'All';
  String _selectedBatch = 'All';
  String _selectedPlacementStatus = 'All';
  String _sortBy = 'name';
  bool _sortAscending = true;
  final List<String> _selectedStudents = [];
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          // Header Section
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Student Management',
                          style: GoogleFonts.outfit(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage student profiles, track progress & monitor placements',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const CertificateVerificationScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.verified_user_outlined),
                          label: const Text('Verify Certificates'),
                        ),
                        const SizedBox(width: 16),
                        OutlinedButton.icon(
                          onPressed: () => _exportStudentData(),
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('Export Data'),
                        ),
                        const SizedBox(width: 16),
                        OutlinedButton.icon(
                          onPressed: () {
                            // Force refresh the providers
                            ref.invalidate(studentsProvider);
                            ref.invalidate(studentStatsProvider);
                            ref.invalidate(currentCollegeProvider);
                          },
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Refresh'),
                        ),
                        const SizedBox(width: 16),
                        FilledButton.icon(
                          onPressed: () => _showInviteStudentsDialog(),
                          icon: const Icon(Icons.person_add_rounded),
                          label: const Text('Invite Students'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Stats Panel
                const StudentStatsPanel(),

                const SizedBox(height: 24),

                // Search and Filter Bar
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search by name, USN, email, or skills...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_searchQuery.isNotEmpty)
                                IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                  icon: const Icon(Icons.clear_rounded),
                                ),
                              IconButton(
                                onPressed: () => setState(
                                  () => _showFilters = !_showFilters,
                                ),
                                icon: Icon(
                                  _showFilters
                                      ? Icons.filter_list_off
                                      : Icons.filter_list,
                                  color: _showFilters
                                      ? AppTheme.primaryColor
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _sortBy,
                          items:
                              [
                                {'value': 'name', 'label': 'Sort by Name'},
                                {'value': 'cgpa', 'label': 'Sort by CGPA'},
                                {
                                  'value': 'completion',
                                  'label': 'Sort by Profile Completion',
                                },
                                {
                                  'value': 'last_active',
                                  'label': 'Sort by Last Active',
                                },
                              ].map((item) {
                                return DropdownMenuItem(
                                  value: item['value'],
                                  child: Text(item['label']!),
                                );
                              }).toList(),
                          onChanged: (value) {
                            setState(() => _sortBy = value!);
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                // Filters Panel (Collapsible)
                if (_showFilters) ...[
                  const SizedBox(height: 16),
                  StudentFiltersPanel(
                    selectedDepartment: _selectedDepartment,
                    selectedBatch: _selectedBatch,
                    selectedPlacementStatus: _selectedPlacementStatus,
                    onDepartmentChanged: (value) =>
                        setState(() => _selectedDepartment = value),
                    onBatchChanged: (value) =>
                        setState(() => _selectedBatch = value),
                    onPlacementStatusChanged: (value) =>
                        setState(() => _selectedPlacementStatus = value),
                    onClearFilters: () => setState(() {
                      _selectedDepartment = 'All';
                      _selectedBatch = 'All';
                      _selectedPlacementStatus = 'All';
                    }),
                  ),
                ],
              ],
            ),
          ),

          // Bulk Actions Panel (when students are selected)
          if (_selectedStudents.isNotEmpty)
            BulkActionsPanel(
              selectedCount: _selectedStudents.length,
              onSendMessage: () => _sendBulkMessage(),
              onExportSelected: () => _exportSelectedStudents(),
              onAssignTest: () => _assignBulkTest(),
              onClearSelection: () => setState(() => _selectedStudents.clear()),
            ),

          // Tab Bar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primaryColor,
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: AppTheme.primaryColor,
              labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600),
              isScrollable: true,
              tabs: const [
                Tab(text: 'All Students'),
                Tab(text: 'Pending Verification'),
                Tab(text: 'Active Students'),
                Tab(text: 'Placed Students'),
                Tab(text: 'Need Attention'),
              ],
            ),
          ),

          // Content Area
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                print('UI: Building student management screen');

                // Get college first
                final collegeAsync = ref.watch(currentCollegeProvider);

                return collegeAsync.when(
                  data: (college) {
                    if (college == null) {
                      return const Center(
                        child: Text('No college found for current user'),
                      );
                    }

                    print('UI: College found: ${college['id']}');
                    final studentsAsync = ref.watch(
                      studentsProvider(college['id']),
                    );

                    return studentsAsync.when(
                      data: (students) {
                        print('UI: Received ${students.length} students in UI');
                        if (students.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.people_outline_rounded,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No students found',
                                  style: GoogleFonts.outfit(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Students will appear here once they register for your college.',
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 24),
                                FilledButton.icon(
                                  onPressed: () => _showInviteStudentsDialog(),
                                  icon: const Icon(Icons.person_add_rounded),
                                  label: const Text('Invite Students'),
                                ),
                              ],
                            ),
                          );
                        }

                        final filteredStudents = _filterAndSortStudents(
                          students,
                        );
                        print(
                          'UI: After filtering: ${filteredStudents.length} students',
                        );

                        return TabBarView(
                          controller: _tabController,
                          children: [
                            _buildStudentGrid(filteredStudents, 'all'),
                            _buildStudentGrid(filteredStudents, 'pending'),
                            _buildStudentGrid(filteredStudents, 'verified'),
                            _buildStudentGrid(filteredStudents, 'placed'),
                            _buildStudentGrid(filteredStudents, 'attention'),
                          ],
                        );
                      },
                      loading: () {
                        print('UI: Students still loading...');
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text('Loading students...'),
                            ],
                          ),
                        );
                      },
                      error: (err, stack) {
                        print('UI: Error in students: $err');
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 64,
                                color: Colors.red[300],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Error loading students',
                                style: GoogleFonts.outfit(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.red[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Please check your connection and try again.',
                                style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: () {
                                  // Refresh the data
                                  ref.invalidate(studentsProvider);
                                },
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () {
                    print('UI: College still loading...');
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Loading college information...'),
                        ],
                      ),
                    );
                  },
                  error: (err, stack) {
                    print('UI: Error in college: $err');
                    return Center(child: Text('Error loading college: $err'));
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _filterAndSortStudents(
    List<Map<String, dynamic>> students,
  ) {
    var filtered = students.where((student) {
      // Extract nested data safely
      final studentProfile = student['student_profiles'] is List
          ? (student['student_profiles'] as List).isNotEmpty
                ? (student['student_profiles'] as List)[0]
                : {}
          : student['student_profiles'] ?? {};

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final name = (student['full_name'] ?? '').toString().toLowerCase();
        final email = (student['email'] ?? '').toString().toLowerCase();
        final usn = (studentProfile['usn'] ?? '').toString().toLowerCase();

        if (!name.contains(query) &&
            !email.contains(query) &&
            !usn.contains(query)) {
          return false;
        }
      }

      // Placement status filter
      if (_selectedPlacementStatus != 'All') {
        final status = studentProfile['placement_status'] ?? 'seeking';
        if (status != _selectedPlacementStatus) {
          return false;
        }
      }

      return true;
    }).toList();

    // Sort students
    filtered.sort((a, b) {
      int comparison = 0;

      final aProfile = a['student_profiles'] is List
          ? (a['student_profiles'] as List).isNotEmpty
                ? (a['student_profiles'] as List)[0]
                : {}
          : a['student_profiles'] ?? {};
      final bProfile = b['student_profiles'] is List
          ? (b['student_profiles'] as List).isNotEmpty
                ? (b['student_profiles'] as List)[0]
                : {}
          : b['student_profiles'] ?? {};

      switch (_sortBy) {
        case 'name':
          comparison = (a['full_name'] ?? '').compareTo(b['full_name'] ?? '');
          break;
        case 'cgpa':
          final aCgpa = (aProfile['cgpa'] ?? 0.0) as num;
          final bCgpa = (bProfile['cgpa'] ?? 0.0) as num;
          comparison = aCgpa.compareTo(bCgpa);
          break;
        case 'completion':
          final aCompletion = (a['profile_completion'] ?? 0) as int;
          final bCompletion = (b['profile_completion'] ?? 0) as int;
          comparison = aCompletion.compareTo(bCompletion);
          break;
        case 'last_active':
          final aActive =
              DateTime.tryParse(a['updated_at'] ?? '') ?? DateTime.now();
          final bActive =
              DateTime.tryParse(b['updated_at'] ?? '') ?? DateTime.now();
          comparison = aActive.compareTo(bActive);
          break;
      }

      return _sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  Widget _buildStudentGrid(
    List<Map<String, dynamic>> allStudents,
    String filterStatus,
  ) {
    // Filter by tab status
    final filtered = allStudents.where((student) {
      final studentProfile = student['student_profiles'] is List
          ? (student['student_profiles'] as List).isNotEmpty
                ? (student['student_profiles'] as List)[0]
                : {}
          : student['student_profiles'] ?? {};

      switch (filterStatus) {
        case 'all':
          return true;
        case 'pending':
          return (student['is_verified'] ?? false) == false;
        case 'verified':
          return (student['is_verified'] ?? false) == true &&
              (studentProfile['placement_status'] ?? 'seeking') != 'placed';
        case 'placed':
          return (studentProfile['placement_status'] ?? 'seeking') == 'placed';
        case 'attention':
          return (student['profile_completion'] ?? 0) < 70;
        default:
          return true;
      }
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline_rounded,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No students found',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getEmptyStateMessage(filterStatus),
              style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          childAspectRatio: 1.1,
        ),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final student = filtered[index];
          final isSelected = _selectedStudents.contains(student['id']);

          return StudentCard(
            student: student,
            isSelected: isSelected,
            onTap: () => _viewStudentDetails(student),
            onSelect: (selected) {
              setState(() {
                if (selected) {
                  _selectedStudents.add(student['id']);
                } else {
                  _selectedStudents.remove(student['id']);
                }
              });
            },
            onMessage: () => _messageStudent(student),
            onAssignTest: () => _assignTestToStudent(student),
          );
        },
      ),
    );
  }

  String _getEmptyStateMessage(String filterStatus) {
    switch (filterStatus) {
      case 'pending':
        return 'No students pending verification.\nAll students have been processed.';
      case 'verified':
        return 'No active students found.\nInvite students to get started.';
      case 'placed':
        return 'No students have been placed yet.\nStart organizing placement drives.';
      case 'attention':
        return 'Great! All students are on track.\nNo immediate attention required.';
      default:
        return 'No students found matching your criteria.\nTry adjusting your filters.';
    }
  }

  void _showInviteStudentsDialog() {
    showDialog(
      context: context,
      builder: (context) => const InviteStudentsDialog(),
    );
  }

  void _exportStudentData() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Exporting student data...')));
  }

  void _sendBulkMessage() {
    showDialog(
      context: context,
      builder: (context) => BulkMessageDialog(
        studentIds: _selectedStudents,
        studentCount: _selectedStudents.length,
      ),
    );
  }

  void _exportSelectedStudents() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Exporting ${_selectedStudents.length} selected students',
        ),
      ),
    );
  }

  void _assignBulkTest() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Assigning test to ${_selectedStudents.length} students'),
      ),
    );
  }

  void _viewStudentDetails(Map<String, dynamic> student) {
    // Navigate to student details page
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Viewing details for ${student['full_name']}')),
    );
  }

  void _messageStudent(Map<String, dynamic> student) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Messaging ${student['full_name']}')),
    );
  }

  void _assignTestToStudent(Map<String, dynamic> student) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Assigning test to ${student['full_name']}')),
    );
  }
}
