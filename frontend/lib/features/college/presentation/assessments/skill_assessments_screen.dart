import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/college_providers.dart';
import 'widgets/assessment_card.dart';
import 'widgets/create_assessment_dialog.dart';
import 'widgets/assessment_stats_panel.dart';

class SkillAssessmentsScreen extends ConsumerStatefulWidget {
  const SkillAssessmentsScreen({super.key});

  @override
  ConsumerState<SkillAssessmentsScreen> createState() => _SkillAssessmentsScreenState();
}

class _SkillAssessmentsScreenState extends ConsumerState<SkillAssessmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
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
                          'Skill Assessments',
                          style: GoogleFonts.outfit(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Create, manage and track skill validation tests',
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
                          onPressed: () => _showQuestionBankDialog(),
                          icon: const Icon(Icons.quiz_rounded),
                          label: const Text('Question Bank'),
                        ),
                        const SizedBox(width: 16),
                        FilledButton.icon(
                          onPressed: () => _showCreateAssessmentDialog(),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Create Assessment'),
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
                const AssessmentStatsPanel(),
                
                const SizedBox(height: 24),
                
                // Search Bar
                TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search assessments by skill, title, or category...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () => setState(() => _searchQuery = ''),
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                ),
              ],
            ),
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
                Tab(text: 'All Assessments'),
                Tab(text: 'Programming'),
                Tab(text: 'Aptitude'),
                Tab(text: 'Domain Knowledge'),
                Tab(text: 'Soft Skills'),
              ],
            ),
          ),
          
          // Content Area
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAssessmentsGrid('all'),
                _buildAssessmentsGrid('programming'),
                _buildAssessmentsGrid('aptitude'),
                _buildAssessmentsGrid('domain'),
                _buildAssessmentsGrid('soft_skills'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentsGrid(String category) {
    final assessmentsAsync = ref.watch(assessmentsProvider({
      'category': category == 'all' ? null : category,
      'isActive': 'true',
    }));
    
    return assessmentsAsync.when(
      data: (assessments) {
        // Apply search filter
        final filteredAssessments = assessments.where((assessment) {
          if (_searchQuery.isEmpty) return true;
          
          final title = assessment['title']?.toString().toLowerCase() ?? '';
          final description = assessment['description']?.toString().toLowerCase() ?? '';
          final query = _searchQuery.toLowerCase();
          
          return title.contains(query) || description.contains(query);
        }).toList();

        if (filteredAssessments.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.assignment_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No assessments found',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create your first assessment to get started',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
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
              childAspectRatio: 1.3,
            ),
            itemCount: filteredAssessments.length,
            itemBuilder: (context, index) {
              final assessment = filteredAssessments[index];
              return AssessmentCard(
                assessment: assessment,
                onTap: () => _viewAssessmentDetails(assessment),
                onEdit: () => _editAssessment(assessment),
                onDuplicate: () => _duplicateAssessment(assessment),
                onDelete: () => _deleteAssessment(assessment),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text('Error loading assessments: $error'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.invalidate(assessmentsProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateAssessmentDialog() {
    showDialog(
      context: context,
      builder: (context) => CreateAssessmentDialog(
        onAssessmentCreated: (assessmentData) async {
          try {
            await ref.read(assessmentsNotifierProvider.notifier).createAssessment(assessmentData);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${assessmentData['title']} created successfully!')),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error creating assessment: $e')),
              );
            }
          }
        },
      ),
    );
  }

  void _showQuestionBankDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Question Bank feature coming soon!')),
    );
  }

  void _viewAssessmentDetails(Map<String, dynamic> assessment) {
    print('View assessment: ${assessment['title']}');
  }

  void _editAssessment(Map<String, dynamic> assessment) {
    print('Edit assessment: ${assessment['title']}');
  }

  void _duplicateAssessment(Map<String, dynamic> assessment) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${assessment['title']} duplicated')),
    );
  }

  void _deleteAssessment(Map<String, dynamic> assessment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Assessment'),
        content: Text('Are you sure you want to delete "${assessment['title']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(assessmentsNotifierProvider.notifier).deleteAssessment(assessment['id']);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${assessment['title']} deleted')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting assessment: $e')),
                  );
                }
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}