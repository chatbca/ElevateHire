import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class TestResultsScreen extends StatelessWidget {
  final Map<String, dynamic> resultData;
  final int totalQuestions;

  const TestResultsScreen({
    super.key,
    required this.resultData,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    final score = num.tryParse(resultData['score'].toString()) ?? 0;
    final percentage = num.tryParse(resultData['percentage'].toString()) ?? 0;
    final correctCount =
        int.tryParse(resultData['correct_answers'].toString()) ?? 0;
    final wrongCount =
        int.tryParse(resultData['incorrect_answers'].toString()) ?? 0;
    final unansweredCount =
        int.tryParse(resultData['unanswered'].toString()) ?? 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Test Results'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Score Circle
            TweenAnimationBuilder<double>(
              duration: 800.ms,
              tween: Tween(begin: 0, end: percentage / 100),
              builder: (context, value, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: CircularProgressIndicator(
                        value: value,
                        strokeWidth: 20,
                        backgroundColor: Colors.grey[100],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getScoreColor(percentage.toDouble()),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(value * 100).toInt()}%',
                          style: GoogleFonts.outfit(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textColor,
                          ),
                        ),
                        Text(
                          'Score: $score',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 48),

            // Stats Grid
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Correct',
                    correctCount.toString(),
                    Icons.check_circle_outline,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Wrong',
                    wrongCount.toString(),
                    Icons.highlight_off,
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Skipped',
                    unansweredCount.toString(),
                    Icons.remove_circle_outline,
                    Colors.orange,
                  ),
                ),
              ],
            ).animate().slideY(begin: 0.2, end: 0, delay: 200.ms),

            const SizedBox(height: 32),

            // Message
            Text(
              _getFeedbackMessage(percentage.toDouble()),
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppTheme.textColor,
              ),
            ).animate().fadeIn(delay: 500.ms),

            const SizedBox(height: 48),

            // Buttons
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Back to Dashboard',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.clayDecoration.copyWith(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double percentage) {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 60) return Colors.blue;
    if (percentage >= 40) return Colors.orange;
    return Colors.red;
  }

  String _getFeedbackMessage(double percentage) {
    if (percentage >= 90) return 'Outstanding! 🏆';
    if (percentage >= 80) return 'Great Job! 🌟';
    if (percentage >= 60) return 'Good Effort! 👍';
    if (percentage >= 40) return 'Keep Practicing! 💪';
    return 'Don\'t Give Up! 📚';
  }
}
