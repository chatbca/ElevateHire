import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'interview_providers.dart';
import '../domain/interview_models.dart';
import 'video_practice_screen.dart';
import 'coding_practice_screen.dart';
import 'widgets/shared_widgets.dart';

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
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6EC9F5), Color(0xFF4A90E2)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 12 : 20,
                vertical: 8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          'Practice Questions',
                          style: GoogleFonts.poppins(
                            fontSize: isSmallScreen ? 18 : 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: categoriesAsync.when(
                      data: (rawCategories) {
                        if (rawCategories.isEmpty) return const SizedBox();

                        final uniqueCategories = <String, InterviewCategory>{};
                        for (var c in rawCategories) {
                          String key = c.name;
                          if (key == 'Technical (Java)') key = 'Technical';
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

                        return TabBar(
                          controller: _tabController,
                          isScrollable: true,
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.white70,
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          unselectedLabelStyle: GoogleFonts.poppins(
                            fontSize: 14,
                          ),
                          indicatorColor: Colors.white,
                          indicatorWeight: 3,
                          tabs: categories.map((c) {
                            String label = c.name;
                            if (label == 'Technical (Java)')
                              label = 'Technical';
                            return Tab(text: label);
                          }).toList(),
                        );
                      },
                      loading: () => const SizedBox(),
                      error: (_, __) => const SizedBox(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: categoriesAsync.when(
        data: (rawCategories) {
          if (rawCategories.isEmpty) {
            return const EmptyState(
              title: 'No Categories Available',
              message: 'Practice categories will appear here',
              icon: Icons.category_outlined,
            );
          }

          final uniqueCategories = <String, InterviewCategory>{};
          for (var c in rawCategories) {
            String key = c.name;
            if (key == 'Technical (Java)') key = 'Technical';
            if (!uniqueCategories.containsKey(key)) {
              uniqueCategories[key] = c;
            }
          }

          final categories = uniqueCategories.values.toList();

          return TabBarView(
            controller: _tabController,
            children: categories
                .map((c) => _QuestionList(category: c))
                .toList(),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => EmptyState(
          title: 'Error Loading Categories',
          message: e.toString(),
          icon: Icons.error_outline,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }
}

class _QuestionList extends ConsumerWidget {
  final InterviewCategory category;
  const _QuestionList({required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questionsAsync = ref.watch(interviewQuestionsProvider(category.id));
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;

    return questionsAsync.when(
      data: (questions) {
        if (questions.isEmpty) {
          return const EmptyState(
            title: 'No Questions Yet',
            message: 'Questions will appear here once added',
            icon: Icons.quiz_outlined,
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
          itemCount: questions.length,
          itemBuilder: (context, index) {
            final q = questions[index];
            final colors = [
              const Color(0xFF6EC9F5),
              const Color(0xFFF97316),
              const Color(0xFF10B981),
              const Color(0xFF8B5CF6),
            ];
            final color = colors[index % colors.length];

            final difficultyColor = q.difficulty == 'easy'
                ? Colors.green
                : q.difficulty == 'medium'
                ? Colors.orange
                : Colors.red;

            return Card(
              margin: EdgeInsets.only(bottom: isSmallScreen ? 12 : 16),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: color.withOpacity(0.2)),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color.withOpacity(0.05), Colors.white],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  onTap: () {
                    if (q.questionType == 'coding') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CodingPracticeScreen(question: q),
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
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
                    child: Row(
                      children: [
                        Container(
                          width: isSmallScreen ? 50 : 60,
                          height: isSmallScreen ? 50 : 60,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [color, color.withOpacity(0.7)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: GoogleFonts.poppins(
                                fontSize: isSmallScreen ? 20 : 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: isSmallScreen ? 12 : 16),
                        Expanded(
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
                                      color: difficultyColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: difficultyColor.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Text(
                                      q.difficulty.toUpperCase(),
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: difficultyColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          q.questionType == 'coding'
                                              ? Icons.code
                                              : Icons.videocam,
                                          size: 12,
                                          color: color,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          q.questionType == 'coding'
                                              ? 'CODING'
                                              : 'VIDEO',
                                          style: GoogleFonts.poppins(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: color,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: isSmallScreen ? 8 : 10),
                              Text(
                                q.questionText,
                                style: GoogleFonts.poppins(
                                  fontSize: isSmallScreen ? 14 : 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: isSmallScreen ? 16 : 18,
                          color: color,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => EmptyState(
        title: 'Error Loading Questions',
        message: e.toString(),
        icon: Icons.error_outline,
      ),
    );
  }
}
