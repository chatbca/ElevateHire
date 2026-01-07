import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/interview_models.dart';
import '../interview_providers.dart';

class ManageQuestionsScreen extends ConsumerStatefulWidget {
  final String? initialCategoryId;
  const ManageQuestionsScreen({super.key, this.initialCategoryId});

  @override
  ConsumerState<ManageQuestionsScreen> createState() =>
      _ManageQuestionsScreenState();
}

class _ManageQuestionsScreenState extends ConsumerState<ManageQuestionsScreen> {
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.initialCategoryId;
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(interviewCategoriesProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          'Manage Question Bank',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      floatingActionButton: _selectedCategoryId != null
          ? FloatingActionButton.extended(
              onPressed: () => _showAddQuestionSheet(context),
              label: const Text('Add Question'),
              icon: const Icon(Icons.add_circle_outline),
              backgroundColor: Colors.blue.shade800,
            )
          : null,
      body: Column(
        children: [
          // 1. Top Section: Filters & Context
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: categoriesAsync.when(
              data: (categories) {
                if (categories.isEmpty) return const SizedBox.shrink();
                // Auto-select first if none selected
                if (_selectedCategoryId == null && categories.isNotEmpty) {
                  Future.microtask(() {
                    if (mounted)
                      setState(() => _selectedCategoryId = categories.first.id);
                  });
                }
                return DropdownButtonFormField<String>(
                  value: _selectedCategoryId,
                  decoration: InputDecoration(
                    labelText: 'Select Topic / Set',
                    labelStyle: GoogleFonts.poppins(
                      color: Colors.blue.shade800,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.blue.shade50.withOpacity(0.3),
                    prefixIcon: Icon(
                      Icons.folder_open,
                      color: Colors.blue.shade800,
                    ),
                  ),
                  items: categories
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            c.name,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() => _selectedCategoryId = val);
                  },
                );
              },
              loading: () => const SizedBox(
                height: 50,
                child: Center(child: LinearProgressIndicator()),
              ),
              error: (e, s) => const SizedBox.shrink(),
            ),
          ),

          // 2. Questions List
          Expanded(
            child: _selectedCategoryId == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.category,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Select a category to view questions",
                          style: GoogleFonts.poppins(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : Consumer(
                    builder: (context, ref, child) {
                      final questionsAsync = ref.watch(
                        interviewQuestionsProvider(_selectedCategoryId!),
                      );
                      return questionsAsync.when(
                        data: (questions) {
                          if (questions.isEmpty) {
                            return Center(
                              child: Text(
                                'No questions yet. Add one!',
                                style: GoogleFonts.poppins(),
                              ),
                            );
                          }

                          // Calculate quick stats
                          final easyCount = questions
                              .where((q) => q.difficulty == 'Easy')
                              .length;
                          final hardCount = questions
                              .where((q) => q.difficulty == 'Hard')
                              .length;

                          return ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              // Stats Row
                              Row(
                                children: [
                                  _buildStatChip(
                                    label: 'Total',
                                    count: questions.length,
                                    color: Colors.blue,
                                  ),
                                  const SizedBox(width: 8),
                                  _buildStatChip(
                                    label: 'Easy',
                                    count: easyCount,
                                    color: Colors.green,
                                  ),
                                  const SizedBox(width: 8),
                                  _buildStatChip(
                                    label: 'Hard',
                                    count: hardCount,
                                    color: Colors.red,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Question Cards
                              ...questions
                                  .map((q) => _buildQuestionCard(q))
                                  .toList(),

                              const SizedBox(height: 80), // Fab space
                            ],
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, s) => Center(child: Text('Error: $e')),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required String label,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        "$label: $count",
        style: GoogleFonts.poppins(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildQuestionCard(InterviewQuestion q) {
    Color diffColor = Colors.orange;
    if (q.difficulty == 'Easy') diffColor = Colors.green;
    if (q.difficulty == 'Hard') diffColor = Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: diffColor.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  q.questionType == 'coding' ? Icons.code : Icons.videocam,
                  size: 16,
                  color: diffColor,
                ),
                const SizedBox(width: 8),
                Text(
                  "${q.difficulty} • ${q.questionType.toUpperCase()}",
                  style: GoogleFonts.poppins(
                    color: diffColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: Colors.grey,
                  ),
                  onPressed: () async {
                    await Supabase.instance.client
                        .from('interview_questions')
                        .delete()
                        .eq('id', q.id);
                    ref.invalidate(
                      interviewQuestionsProvider(_selectedCategoryId!),
                    );
                  },
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q.questionText,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                if (q.expectedKeywords != null &&
                    q.expectedKeywords!.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: q.expectedKeywords!
                        .map(
                          (k) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              "#$k",
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  )
                else
                  Text(
                    "No keywords defined.",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddQuestionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddQuestionSheet(categoryId: _selectedCategoryId!),
    ).then((val) {
      if (val == true) {
        ref.invalidate(interviewQuestionsProvider(_selectedCategoryId!));
      }
    });
  }
}

class _AddQuestionSheet extends StatefulWidget {
  final String categoryId;
  const _AddQuestionSheet({required this.categoryId});

  @override
  State<_AddQuestionSheet> createState() => _AddQuestionSheetState();
}

class _AddQuestionSheetState extends State<_AddQuestionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _keywordsController = TextEditingController();
  String _selectedDifficulty = 'Medium';
  String _selectedType = 'video';
  bool _isLoading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final keywords = _keywordsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      await Supabase.instance.client.from('interview_questions').insert({
        'question_text': _questionController.text,
        'difficulty': _selectedDifficulty,
        'category_id': widget.categoryId,
        'expected_keywords': keywords,
        'question_type': _selectedType,
      });

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Add New Question",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            TextFormField(
              controller: _questionController,
              decoration: InputDecoration(
                labelText: 'Question Text',
                hintText: 'e.g., Explain the difference between...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              maxLines: 3,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _keywordsController,
              decoration: InputDecoration(
                labelText: 'Keywords (for AI grading)',
                hintText: 'comma, separated, tags',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.tag),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedDifficulty,
                    decoration: InputDecoration(
                      labelText: 'Difficulty',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: ['Easy', 'Medium', 'Hard']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedDifficulty = v!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: InputDecoration(
                      labelText: 'Type',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: ['video', 'coding']
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(e.toUpperCase()),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _selectedType = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade800,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Add to Question Bank',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
