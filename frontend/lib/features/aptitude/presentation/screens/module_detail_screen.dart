import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/aptitude_module.dart';
import '../controllers/aptitude_controller.dart';
import '../../domain/test_attempt.dart';
import 'test_taking_screen.dart';

class ModuleDetailScreen extends ConsumerStatefulWidget {
  final AptitudeModule module;

  const ModuleDetailScreen({super.key, required this.module});

  @override
  ConsumerState<ModuleDetailScreen> createState() => _ModuleDetailScreenState();
}

class _ModuleDetailScreenState extends ConsumerState<ModuleDetailScreen> {
  String _selectedDifficulty = 'medium';
  bool _isStarting = false;

  @override
  Widget build(BuildContext context) {
    Color moduleColor;
    try {
      moduleColor = widget.module.colorCode != null
          ? Color(int.parse(widget.module.colorCode!.replaceAll('#', '0xFF')))
          : Colors.blueAccent;
    } catch (_) {
      moduleColor = Colors.blueAccent;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Center(
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: moduleColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  widget.module.icon ?? '📝',
                  style: const TextStyle(fontSize: 64),
                ),
              ).animate().scale(curve: Curves.easeOutBack),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                widget.module.name,
                style: GoogleFonts.outfit(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textColor,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                widget.module.description,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ),
            const SizedBox(height: 48),

            // Start Practice Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: AppTheme.clayDecoration.copyWith(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: moduleColor.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Start Practice Test',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Select Difficulty',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: widget.module.difficultyLevels.map((difficulty) {
                      final isSelected = _selectedDifficulty == difficulty;
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: ChoiceChip(
                          label: Text(
                            difficulty[0].toUpperCase() +
                                difficulty.substring(1),
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected)
                              setState(() => _selectedDifficulty = difficulty);
                          },
                          selectedColor: moduleColor,
                          backgroundColor: Colors.grey[100],
                          side: BorderSide.none,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isStarting ? null : _startTest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: moduleColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isStarting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Start Test',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ).animate().slideY(begin: 0.2, end: 0, delay: 200.ms),
          ],
        ),
      ),
    );
  }

  Future<void> _startTest() async {
    setState(() => _isStarting = true);
    try {
      final practiceTests = await ref
          .read(aptitudeRepositoryProvider)
          .getPracticeTests(widget.module.id);

      if (practiceTests.isEmpty) {
        throw Exception(
          'No practice test configuration found for this module.',
        );
      }

      final testToStart = practiceTests.first;

      final result = await ref
          .read(aptitudeRepositoryProvider)
          .startTest(testId: testToStart.id, testType: 'practice');

      if (mounted) {
        final attempt = result['attempt'] as TestAttempt;
        final settings = result['settings'] as Map<String, dynamic>;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                TestTakingScreen(attempt: attempt, settings: settings),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isStarting = false);
      }
    }
  }
}
