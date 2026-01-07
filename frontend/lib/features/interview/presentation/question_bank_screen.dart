import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'interview_providers.dart';
import '../domain/interview_models.dart';
import 'video_practice_screen.dart'; // Will be created next
import 'coding_practice_screen.dart'; // Will be created next

class QuestionBankScreen extends ConsumerStatefulWidget {
  const QuestionBankScreen({super.key});

  @override
  ConsumerState<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends ConsumerState<QuestionBankScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(interviewCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Practice Questions',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      body: categoriesAsync.when(
        data: (rawCategories) {
          if (rawCategories.isEmpty) {
            return const Center(child: Text('No categories found'));
          }

          // Deduplicate and Rename
          final uniqueCategories = <String, InterviewCategory>{};
          for (var c in rawCategories) {
            String key = c.name;
            if (key == 'Technical (Java)') {
              key = 'Technical';
            }

            if (!uniqueCategories.containsKey(key)) {
              uniqueCategories[key] = c;
            }
          }

          final categories = uniqueCategories.values.toList();

          if (_tabController == null ||
              _tabController!.length != categories.length) {
            _tabController = TabController(
              length: categories.length,
              vsync: this,
            );
          }

          return Column(
            children: [
              TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: Colors.blue.shade800,
                unselectedLabelColor: Colors.grey,
                tabs: categories.map((c) {
                  String label = c.name;
                  if (label == 'Technical (Java)') label = 'Technical';
                  return Tab(text: label);
                }).toList(),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: categories
                      .map((c) => _QuestionList(category: c))
                      .toList(),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _QuestionList extends ConsumerWidget {
  final InterviewCategory category;
  const _QuestionList({required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questionsAsync = ref.watch(interviewQuestionsProvider(category.id));

    return questionsAsync.when(
      data: (questions) {
        if (questions.isEmpty) {
          return Center(
            child: Text(
              'No questions added yet.',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: questions.length,
          itemBuilder: (context, index) {
            final q = questions[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getDifficultyColor(
                              q.difficulty,
                            ).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            q.difficulty,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: _getDifficultyColor(q.difficulty),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.videocam,
                          color: Colors.blue,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      q.questionText,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (q.questionType == 'coding') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CodingPracticeScreen(question: q),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VideoPracticeScreen(
                                  question: q,
                                  categoryName: category.name,
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          q.questionType == 'coding'
                              ? 'Star Coding'
                              : 'Start Video',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error loading questions')),
    );
  }

  Color _getDifficultyColor(String diff) {
    switch (diff) {
      case 'Easy':
        return Colors.green;
      case 'Medium':
        return Colors.orange;
      case 'Hard':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }
}
