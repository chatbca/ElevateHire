import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import 'dashboard_controller.dart';

class StudentHomeScreen extends ConsumerWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header
          _buildWelcomeHeader(),
          const SizedBox(height: 32),

          // Progress Trackers
          statsAsync.when(
            data: (stats) => Row(
              children: [
                Expanded(
                  child: _buildProgressCard(
                    'Resume Strength',
                    stats.resumeStrength,
                    AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _buildProgressCard(
                    'Profile Completion',
                    stats.profileCompletion,
                    AppTheme.secondaryColor,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _buildProgressCard(
                    'Skill Score',
                    stats.skillScore,
                    AppTheme.accentColor,
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Text('Error loading stats: $err'),
          ),

          const SizedBox(height: 40),

          // Quick Access Grid
          Text(
            'Quick Access',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 16),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
            childAspectRatio: 1.5,
            children: [
              _buildQuickActionCard(
                'Resume Builder',
                Icons.description_rounded,
                AppTheme.primaryColor,
              ),
              _buildQuickActionCard(
                'Job Listings',
                Icons.work_rounded,
                AppTheme.secondaryColor,
              ),
              _buildQuickActionCard(
                'Aptitude Center',
                Icons.psychology_rounded,
                AppTheme.accentColor,
              ),
              _buildQuickActionCard(
                'Skill Courses',
                Icons.school_rounded,
                Colors.teal[300]!,
              ),
              _buildQuickActionCard(
                'Mock Interview',
                Icons.mic_rounded,
                Colors.orange[300]!,
              ),
              _buildQuickActionCard(
                'Events',
                Icons.event_rounded,
                Colors.pink[300]!,
              ),
            ],
          ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back, Neelu 👋',
              style: GoogleFonts.outfit(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Let\'s make some progress today!',
              style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.notifications_none_rounded, color: Colors.grey),
              const SizedBox(width: 12),
              const CircleAvatar(
                radius: 16,
                backgroundColor: AppTheme.primaryColor,
                child: Icon(Icons.person, size: 20, color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard(String title, double progress, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.clayDecoration.copyWith(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(String title, IconData icon, Color color) {
    return Container(
      decoration: AppTheme.clayDecoration.copyWith(color: Colors.white),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 32),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
