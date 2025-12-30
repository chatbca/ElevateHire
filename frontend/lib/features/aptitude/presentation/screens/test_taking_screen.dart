import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/test_attempt.dart';
import '../../domain/aptitude_question.dart';
import '../controllers/aptitude_controller.dart';
import 'test_results_screen.dart';

class TestTakingScreen extends ConsumerStatefulWidget {
  final TestAttempt attempt;
  final Map<String, dynamic> settings;

  const TestTakingScreen({
    super.key,
    required this.attempt,
    required this.settings,
  });

  @override
  ConsumerState<TestTakingScreen> createState() => _TestTakingScreenState();
}

class _TestTakingScreenState extends ConsumerState<TestTakingScreen>
    with WidgetsBindingObserver {
  late PageController _pageController;
  late Timer _timer;
  int _timeRemainingSeconds = 0;
  int _currentQuestionIndex = 0;

  // Tracking
  final Map<String, int> _answers = {};
  final Set<String> _markedForReview = {};
  final Map<String, int> _timeSpentPerQuestion = {};
  DateTime _questionStartTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController();

    // Initialize timer
    if (widget.attempt.durationSeconds != null) {
      _timeRemainingSeconds = widget.attempt.durationSeconds!;
      _startTimer();
    }

    // Initialize existing answers if resuming
    for (var entry in widget.attempt.answers.entries) {
      _answers[entry.key] = entry.value;
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemainingSeconds <= 0) {
        _timer.cancel();
        _submitTest(timedOut: true);
      } else {
        setState(() {
          _timeRemainingSeconds--;
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Handle backgrounding/security if needed
  }

  void _recordTimeSpent() {
    final questionId = widget.attempt.questions[_currentQuestionIndex].id;
    final elapsed = DateTime.now().difference(_questionStartTime).inSeconds;
    _timeSpentPerQuestion[questionId] =
        (_timeSpentPerQuestion[questionId] ?? 0) + elapsed;
    _questionStartTime = DateTime.now();
  }

  void _onPageChanged(int index) {
    _recordTimeSpent();
    setState(() {
      _currentQuestionIndex = index;
    });
  }

  void _selectAnswer(String questionId, int optionIndex) {
    setState(() {
      _answers[questionId] = optionIndex;
    });
    // Auto-save to backend
    ref
        .read(aptitudeRepositoryProvider)
        .saveAnswer(
          attemptId: widget.attempt.id,
          questionId: questionId,
          selectedOption: optionIndex,
        );
  }

  void _toggleReview() {
    final questionId = widget.attempt.questions[_currentQuestionIndex].id;
    setState(() {
      if (_markedForReview.contains(questionId)) {
        _markedForReview.remove(questionId);
      } else {
        _markedForReview.add(questionId);
      }
    });
  }

  Future<void> _submitTest({bool timedOut = false}) async {
    _recordTimeSpent();
    _timer.cancel();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final result = await ref
          .read(aptitudeRepositoryProvider)
          .submitTest(
            attemptId: widget.attempt.id,
            answers: _answers,
            timePerQuestion: _timeSpentPerQuestion,
          );

      if (mounted) {
        Navigator.pop(context); // Pop loader
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => TestResultsScreen(
              resultData: result,
              totalQuestions: widget.attempt.questions.length,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Pop loader
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to submit test: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = AppTheme.primaryColor;
    final questions = widget.attempt.questions;
    final currentQuestion = questions[_currentQuestionIndex];

    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Quit Test?'),
            content: const Text(
              'Your progress will be saved, but the timer will continue running.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Quit'),
              ),
            ],
          ),
        );
        return shouldExit ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar: Timer & Progress
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          color: _timeRemainingSeconds < 60
                              ? Colors.red
                              : Colors.grey[700],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(_timeRemainingSeconds),
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _timeRemainingSeconds < 60
                                ? Colors.red
                                : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${_currentQuestionIndex + 1}/${questions.length}',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _submitTest,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Submit'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 2),
              LinearProgressIndicator(
                value: (_currentQuestionIndex + 1) / questions.length,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                minHeight: 4,
              ),

              // Question Area
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics:
                      const NeverScrollableScrollPhysics(), // Disable swipe to enforce flow/buttons
                  onPageChanged: _onPageChanged,
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    return _buildQuestionPage(questions[index]);
                  },
                ),
              ),

              // Bottom Navigation
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey[200]!)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Previous
                    if (_currentQuestionIndex > 0)
                      OutlinedButton.icon(
                        onPressed: () {
                          _pageController.previousPage(
                            duration: 300.ms,
                            curve: Curves.easeOut,
                          );
                        },
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Previous'),
                      )
                    else
                      const SizedBox(width: 100),

                    // Mark for Review
                    IconButton(
                      onPressed: _toggleReview,
                      icon: Icon(
                        _markedForReview.contains(currentQuestion.id)
                            ? Icons.flag
                            : Icons.flag_outlined,
                        color: _markedForReview.contains(currentQuestion.id)
                            ? Colors.orange
                            : Colors.grey,
                      ),
                      tooltip: 'Mark for Review',
                    ),

                    // Next
                    if (_currentQuestionIndex < questions.length - 1)
                      ElevatedButton.icon(
                        onPressed: () {
                          _pageController.nextPage(
                            duration: 300.ms,
                            curve: Curves.easeOut,
                          );
                        },
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Next'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: _submitTest,
                        icon: const Icon(Icons.check),
                        label: const Text('Submit Test'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionPage(AptitudeQuestion question) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question.questionText,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          ...List.generate(question.options.length, (index) {
            final option = question.options[index];
            final isSelected = _answers[question.id] == index;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: InkWell(
                onTap: () => _selectAnswer(question.id, index),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryColor.withOpacity(0.1)
                        : Colors.white,
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : Colors.transparent,
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Colors.grey[400]!,
                            width: 2,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : Center(
                                child: Text(
                                  String.fromCharCode(65 + index), // A, B, C, D
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          option,
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Colors.black87,
                            fontWeight: isSelected
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
