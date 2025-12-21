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

// Students Provider with mock data (works with email system)
final studentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  // Mock data for demonstration - replace with actual API call
  return [
    {
      'id': '1',
      'full_name': 'Arjun Sharma',
      'email': 'arjun.sharma@college.edu',
      'usn': 'CS21001',
      'department': 'Computer Science',
      'batch': '2021-2025',
      'semester': 6,
      'cgpa': 8.5,
      'phone': '+91 9876543210',
      'profiles': {'is_verified': true, 'profile_completion': 95},
      'skills': ['Python', 'Java', 'React', 'Node.js'],
      'verified_skills': ['Python', 'Java'],
      'test_scores': {'aptitude': 85, 'technical': 78, 'communication': 82},
      'projects': 5,
      'certifications': 3,
      'placement_status': 'placed',
      'company': 'Google',
      'package': 2400000,
      'last_active': DateTime.now().subtract(const Duration(hours: 2)),
      'joined_date': DateTime.now().subtract(const Duration(days: 180)),
    },
    {
      'id': '2',
      'full_name': 'Priya Patel',
      'email': 'priya.patel@college.edu',
      'usn': 'CS21002',
      'department': 'Computer Science',
      'batch': '2021-2025',
      'semester': 6,
      'cgpa': 9.2,
      'phone': '+91 9876543211',
      'profiles': {'is_verified': true, 'profile_completion': 98},
      'skills': ['Flutter', 'Dart', 'Firebase', 'UI/UX'],
      'verified_skills': ['Flutter', 'Dart'],
      'test_scores': {'aptitude': 92, 'technical': 88, 'communication': 90},
      'projects': 7,
      'certifications': 5,
      'placement_status': 'interviewing',
      'company': null,
      'package': null,
      'last_active': DateTime.now().subtract(const Duration(minutes: 30)),
      'joined_date': DateTime.now().subtract(const Duration(days: 175)),
    },
    {
      'id': '3',
      'full_name': 'Rahul Kumar',
      'email': 'rahul.kumar@college.edu',
      'usn': 'CS21003',
      'department': 'Computer Science',
      'batch': '2021-2025',
      'semester': 6,
      'cgpa': 7.8,
      'phone': '+91 9876543212',
      'profiles': {'is_verified': false, 'profile_completion': 60},
      'skills': ['JavaScript', 'HTML', 'CSS'],
      'verified_skills': [],
      'test_scores': {'aptitude': 65, 'technical': 58, 'communication': 70},
      'projects': 2,
      'certifications': 1,
      'placement_status': 'seeking',
      'company': null,
      'package': null,
      'last_active': DateTime.now().subtract(const Duration(days: 3)),
      'joined_date': DateTime.now().subtract(const Duration(days: 45)),
    },
  ];
});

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
    final studentsAsync = ref.watch(studentsProvider);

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
                  color: Colors.black.withOpacity(0.05),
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
                          onPressed: () => _exportStudentData(),
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('Export Data'),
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
                                onPressed: () => setState(() => _showFilters = !_showFilters),
                                icon: Icon(
                                  _showFilters ? Icons.filter_list_off : Icons.filter_list,
                                  color: _showFilters ? AppTheme.primaryColor : null,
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
                          items: [
                            {'value': 'name', 'label': 'Sort by Name'},
                            {'value': 'cgpa', 'label': 'Sort by CGPA'},
                            {'value': 'completion', 'label': 'Sort by Profile Completion'},
                            {'value': 'last_active', 'label': 'Sort by Last Active'},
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
                    onDepartmentChanged: (value) => setState(() => _selectedDepartment = value),
                    onBatchChanged: (value) => setState(() => _selectedBatch = value),
                    onPlacementStatusChanged: (value) => setState(() => _selectedPlacementStatus = value),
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
            child: studentsAsync.when(
              data: (students) {
                final filteredStudents = _filterAndSortStudents(students);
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
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    const SizedBox(height: 16),
                    Text('Error loading students: $err'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _filterAndSortStudents(List<Map<String, dynamic>> students) {
    var filtered = students.where((student) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final name = student['full_name'].toString().toLowerCase();
        final email = student['email'].toString().toLowerCase();
        final usn = student['usn'].toString().toLowerCase();
        final skills = (student['skills'] as List).join(' ').toLowerCase();
        
        if (!name.contains(query) && 
            !email.contains(query) && 
            !usn.contains(query) && 
            !skills.contains(query)) {
          return false;
        }
      }
      
      // Department filter
      if (_selectedDepartment != 'All' && student['department'] != _selectedDepartment) {
        return false;
      }
      
      // Batch filter
      if (_selectedBatch != 'All' && student['batch'] != _selectedBatch) {
        return false;
      }
      
      // Placement status filter
      if (_selectedPlacementStatus != 'All' && student['placement_status'] != _selectedPlacementStatus) {
        return false;
      }
      
      return true;
    }).toList();
    
    // Sort students
    filtered.sort((a, b) {
      int comparison = 0;
      
      switch (_sortBy) {
        case 'name':
          comparison = a['full_name'].compareTo(b['full_name']);
          break;
        case 'cgpa':
          comparison = (a['cgpa'] as double).compareTo(b['cgpa'] as double);
          break;
        case 'completion':
          comparison = (a['profiles']['profile_completion'] as int).compareTo(b['profiles']['profile_completion'] as int);
          break;
        case 'last_active':
          comparison = (a['last_active'] as DateTime).compareTo(b['last_active'] as DateTime);
          break;
      }
      
      return _sortAscending ? comparison : -comparison;
    });
    
    return filtered;
  }

  Widget _buildStudentGrid(List<Map<String, dynamic>> allStudents, String filterStatus) {
    // Filter by tab status
    final filtered = allStudents.where((student) {
      switch (filterStatus) {
        case 'all':
          return true;
        case 'pending':
          return student['profiles']['is_verified'] == false;
        case 'verified':
          return student['profiles']['is_verified'] == true && student['placement_status'] != 'placed';
        case 'placed':
          return student['placement_status'] == 'placed';
        case 'attention':
          return (student['profiles']['profile_completion'] as int) < 70 || 
                 (student['test_scores']['aptitude'] as int) < 60 ||
                 (student['last_active'] as DateTime).isBefore(DateTime.now().subtract(const Duration(days: 7)));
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
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: Colors.grey[500],
              ),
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exporting student data...')),
    );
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
      SnackBar(content: Text('Exporting ${_selectedStudents.length} selected students')),
    );
  }

  void _assignBulkTest() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Assigning test to ${_selectedStudents.length} students')),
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