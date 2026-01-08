import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/shared_widgets.dart';
import 'interview_providers.dart';
import 'question_bank_screen.dart';

class PracticeArenaScreen extends ConsumerWidget {
  const PracticeArenaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: GradientAppBar(title: 'Practice Arena', showBackButton: true),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;

          if (isDesktop) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: Main content (Categories)
                Expanded(
                  flex: 2,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroSection(context, false),
                        const SizedBox(height: 32),
                        _buildCategorySelection(ref, context, false),
                      ],
                    ),
                  ),
                ),
                // Right: Sticky sidebar with AI info
                SizedBox(
                  width: 350,
                  child: Container(
                    height: constraints.maxHeight,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [const Color(0xFFF8FAFC), Colors.white],
                      ),
                      border: Border(
                        left: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCompactAIFeatures(),
                          const SizedBox(height: 20),
                          _buildCompactScoringTips(),
                          const SizedBox(height: 20),
                          _buildMotivationCard(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          } else {
            // Mobile: Stack vertically
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroSection(context, true),
                  const SizedBox(height: 24),
                  _buildCategorySelection(ref, context, true),
                  const SizedBox(height: 24),
                  _buildCompactAIFeatures(),
                  const SizedBox(height: 20),
                  _buildCompactScoringTips(),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 20 : 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF97316), Color(0xFFD97706)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF97316).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.psychology_rounded,
                  color: Colors.white,
                  size: isSmallScreen ? 32 : 40,
                ),
              ),
              SizedBox(width: isSmallScreen ? 12 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI-Powered Practice',
                      style: GoogleFonts.poppins(
                        fontSize: isSmallScreen ? 22 : 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Smart Evaluation Engine',
                      style: GoogleFonts.poppins(
                        fontSize: isSmallScreen ? 13 : 15,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 16 : 20),
          Text(
            'Practice with our advanced AI that evalulates your responses in real-time, analyzing content quality, communication skills, and technical accuracy.',
            style: GoogleFonts.poppins(
              fontSize: isSmallScreen ? 13 : 15,
              color: Colors.white,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIFeatures(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How Our AI Works',
          style: GoogleFonts.poppins(
            fontSize: isSmallScreen ? 18 : 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: isSmallScreen ? 12 : 16),
        _buildFeatureCard(
          icon: Icons.analytics_outlined,
          title: 'Real-time Analysis',
          description:
              'Our AI analyzes your speech patterns, clarity, and content relevance as you speak.',
          color: const Color(0xFF6EC9F5),
          isSmallScreen: isSmallScreen,
        ),
        SizedBox(height: isSmallScreen ? 12 : 16),
        _buildFeatureCard(
          icon: Icons.auto_awesome,
          title: 'Smart Scoring',
          description:
              'Get instant feedback on technical accuracy, communication skills, and overall presentation.',
          color: const Color(0xFF10B981),
          isSmallScreen: isSmallScreen,
        ),
        SizedBox(height: isSmallScreen ? 12 : 16),
        _buildFeatureCard(
          icon: Icons.trending_up,
          title: 'Personalized Improvement',
          description:
              'Receive tailored suggestions to enhance your interview performance with each practice session.',
          color: const Color(0xFF8B5CF6),
          isSmallScreen: isSmallScreen,
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required bool isSmallScreen,
  }) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: isSmallScreen ? 28 : 32),
          ),
          SizedBox(width: isSmallScreen ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 15 : 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: isSmallScreen ? 12 : 14,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoringTips(bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tips to Score Better',
          style: GoogleFonts.poppins(
            fontSize: isSmallScreen ? 18 : 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: isSmallScreen ? 12 : 16),
        Container(
          padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF6EC9F5).withOpacity(0.1),
                const Color(0xFF4A90E2).withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF6EC9F5).withOpacity(0.3)),
          ),
          child: Column(
            children: [
              _buildTip(
                '1',
                'Speak Clearly',
                'Articulate your words clearly and maintain a steady pace. Avoid filler words like "um" and "uh".',
                isSmallScreen,
              ),
              SizedBox(height: isSmallScreen ? 12 : 16),
              _buildTip(
                '2',
                'Structure Your Answer',
                'Use frameworks like STAR (Situation, Task, Action, Result) to organize your response effectively.',
                isSmallScreen,
              ),
              SizedBox(height: isSmallScreen ? 12 : 16),
              _buildTip(
                '3',
                'Be Specific',
                'Provide concrete examples and technical details. Generic answers score lower than specific, detailed responses.',
                isSmallScreen,
              ),
              SizedBox(height: isSmallScreen ? 12 : 16),
              _buildTip(
                '4',
                'Maintain Eye Contact',
                'Look at the camera while speaking. This shows confidence and engagement.',
                isSmallScreen,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTip(
    String number,
    String title,
    String description,
    bool isSmallScreen,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: isSmallScreen ? 32 : 40,
          height: isSmallScreen ? 32 : 40,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6EC9F5), Color(0xFF4A90E2)],
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: GoogleFonts.poppins(
                fontSize: isSmallScreen ? 16 : 18,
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
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: isSmallScreen ? 14 : 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: GoogleFonts.poppins(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelection(
    WidgetRef ref,
    BuildContext context,
    bool isSmallScreen,
  ) {
    final categoriesAsync = ref.watch(interviewCategoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Your Category',
          style: GoogleFonts.poppins(
            fontSize: isSmallScreen ? 18 : 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: isSmallScreen ? 12 : 16),
        categoriesAsync.when(
          data: (categories) {
            if (categories.isEmpty) {
              return const EmptyState(
                title: 'No Categories Available',
                message:
                    'Practice categories will appear here once added by your college.',
                icon: Icons.category_outlined,
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isSmallScreen ? 1 : 2,
                mainAxisSpacing: isSmallScreen ? 12 : 16,
                crossAxisSpacing: isSmallScreen ? 12 : 16,
                childAspectRatio: isSmallScreen ? 3.5 : 3,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final colors = [
                  const Color(0xFF6EC9F5),
                  const Color(0xFFF97316),
                  const Color(0xFF8B5CF6),
                  const Color(0xFF10B981),
                  const Color(0xFFEF4444),
                ];
                final color = colors[index % colors.length];

                return ActionCard(
                  title: category.name,
                  subtitle: 'Practice ${category.name} questions',
                  icon: Icons.code,
                  color: color,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const QuestionBankScreen(),
                      ),
                    );
                  },
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const EmptyState(
            title: 'Unable to Load Categories',
            message: 'Please check your internet connection and try again.',
            icon: Icons.error_outline,
          ),
        ),
      ],
    );
  }

  // Compact version for sidebar
  Widget _buildCompactAIFeatures() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: Color(0xFFF97316),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'How AI Works',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildCompactFeatureItem(
            Icons.analytics_outlined,
            'Real-time Analysis',
            const Color(0xFF6EC9F5),
          ),
          const SizedBox(height: 8),
          _buildCompactFeatureItem(
            Icons.auto_awesome,
            'Smart Scoring',
            const Color(0xFF10B981),
          ),
          const SizedBox(height: 8),
          _buildCompactFeatureItem(
            Icons.trending_up,
            'Personalized Tips',
            const Color(0xFF8B5CF6),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactFeatureItem(IconData icon, String title, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactScoringTips() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.tips_and_updates,
                color: Color(0xFF6EC9F5),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Scoring Tips',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildCompactTip('1', 'Speak Clearly'),
          const SizedBox(height: 8),
          _buildCompactTip('2', 'Structure Answer'),
          const SizedBox(height: 8),
          _buildCompactTip('3', 'Be Specific'),
          const SizedBox(height: 8),
          _buildCompactTip('4', 'Eye Contact'),
        ],
      ),
    );
  }

  Widget _buildCompactTip(String number, String title) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6EC9F5), Color(0xFF4A90E2)],
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildMotivationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF97316), Color(0xFFD97706)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.emoji_events, color: Colors.white, size: 32),
          const SizedBox(height: 12),
          Text(
            'Ready to Excel?',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start practicing now and boost your confidence!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
