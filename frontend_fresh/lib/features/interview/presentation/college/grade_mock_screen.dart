import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'mock_interview_providers.dart';
import '../../domain/mock_interview_models.dart';
import '../../domain/interview_models.dart';

class GradeMockScreen extends ConsumerStatefulWidget {
  final MockAttempt attempt;

  const GradeMockScreen({super.key, required this.attempt});

  @override
  ConsumerState<GradeMockScreen> createState() => _GradeMockScreenState();
}

class _GradeMockScreenState extends ConsumerState<GradeMockScreen> {
  late TextEditingController _feedbackCtrl;
  late TextEditingController _scoreCtrl;
  VideoPlayerController? _videoCtrl;
  bool _isPlaying = false;
  bool _isSaving = false;

  String? _debugPath;
  String? _debugUrl;
  String? _errorMsg;

  late Future<List<InterviewAttempt>> _answersFuture;

  @override
  void initState() {
    super.initState();
    _feedbackCtrl = TextEditingController(
      text: widget.attempt.facultyFeedback ?? "",
    );
    _scoreCtrl = TextEditingController(
      text: widget.attempt.totalScore?.toString() ?? "",
    );
    _debugPath = widget.attempt.videoPath;

    if (widget.attempt.videoPath != null) {
      _initVideo(widget.attempt.videoPath!);
    } else {
      _errorMsg = "No video path found in attempt record.";
    }

    // Load answers
    _answersFuture = ref
        .read(mockRepositoryProvider)
        .getMockAnswers(widget.attempt.id);
  }

  Future<void> _initVideo(String pathOrUrl) async {
    try {
      String playUrl = pathOrUrl;
      // If it's a storage path (not a full URL), generate signed URL
      if (!pathOrUrl.startsWith('http')) {
        final supabase = Supabase.instance.client;
        // We need to confirm the bucket name. In repository it was 'interview-videos'.
        playUrl = await supabase.storage
            .from('interview-videos')
            .createSignedUrl(pathOrUrl, 3600); // 1 hour expiry
      }

      if (mounted) setState(() => _debugUrl = playUrl);

      _videoCtrl = VideoPlayerController.networkUrl(Uri.parse(playUrl));
      await _videoCtrl!.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Video Error: $e");
      if (mounted) setState(() => _errorMsg = "Init Error: $e");
    }
  }

  @override
  void dispose() {
    _feedbackCtrl.dispose();
    _scoreCtrl.dispose();
    _videoCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Grade: ${widget.attempt.studentName}"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // DEBUG INFO (Temporary)
            if (_errorMsg != null)
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.red.shade100,
                child: Text(
                  _errorMsg!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.grey.shade200,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Debug Path: $_debugPath",
                    style: const TextStyle(fontSize: 10),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Debug URL: ${_debugUrl ?? 'Generating...'}",
                    style: const TextStyle(fontSize: 10),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    "Copy URL",
                    onTap: () {
                      // Optionally copy to clipboard
                    },
                    style: const TextStyle(fontSize: 10, color: Colors.blue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Video Player Area
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                color: Colors.black,
                child: _videoCtrl != null && _videoCtrl!.value.isInitialized
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          VideoPlayer(_videoCtrl!),
                          // Controls Overlay
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (_videoCtrl!.value.isPlaying) {
                                  _videoCtrl!.pause();
                                  _isPlaying = false;
                                } else {
                                  _videoCtrl!.play();
                                  _isPlaying = true;
                                }
                              });
                            },
                            child: Container(
                              color: Colors.transparent, // Hit test
                              child: Center(
                                child: Icon(
                                  _isPlaying
                                      ? Icons.pause_circle_filled
                                      : Icons.play_circle_filled,
                                  color: Colors.white.withOpacity(0.5),
                                  size: 64,
                                ),
                              ),
                            ),
                          ),
                          // Scrubber
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: VideoProgressIndicator(
                              _videoCtrl!,
                              allowScrubbing: true,
                              colors: const VideoProgressColors(
                                playedColor: Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      )
                    : const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // Score Input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      "Total Score (0-100)",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _scoreCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: "Enter Score",
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Feedback Input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      "Faculty Feedback",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _feedbackCtrl,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: "Enter detailed feedback...",
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // DETAILED ANSWERS
            Text(
              "Student Answers",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<InterviewAttempt>>(
              future: _answersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Text("Error loading answers: ${snapshot.error}");
                }
                final answers = snapshot.data ?? [];
                if (answers.isEmpty)
                  return const Text("No detailed answers found.");

                return Column(
                  children: answers.map((answer) {
                    final questionText =
                        answer.question?.questionText ?? "Unknown Question";
                    final start = answer.answerStartOffset ?? 0;
                    final end = answer.answerEndOffset ?? 0;
                    final duration = end - start;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    questionText,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (answer.question?.questionType != 'coding')
                                  IconButton(
                                    icon: const Icon(
                                      Icons.play_circle_outline,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () {
                                      if (_videoCtrl != null &&
                                          _videoCtrl!.value.isInitialized) {
                                        _videoCtrl!.seekTo(
                                          Duration(seconds: start),
                                        );
                                        _videoCtrl!.play();
                                        setState(() => _isPlaying = true);
                                      }
                                    },
                                    tooltip: "Jump to ${start}s",
                                  ),
                              ],
                            ),
                            Text(
                              "Time: ${start}s - ${end}s (${duration}s)",
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),

                            // CODE SNIPPET
                            if (answer.codeAnswer != null &&
                                answer.codeAnswer!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade900,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  answer.codeAnswer!,
                                  style: GoogleFonts.firaCode(
                                    color: Colors.greenAccent,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 48), // Bottom padding
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            onPressed: _saveGrade,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade800,
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    "SAVE GRADE",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveGrade() async {
    final score = int.tryParse(_scoreCtrl.text);
    if (score == null || score < 0 || score > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid score (0-100)")),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await ref
          .read(mockRepositoryProvider)
          .updateMockGrade(widget.attempt.id, score, _feedbackCtrl.text);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Grade Saved!")));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
        setState(() => _isSaving = false);
      }
    }
  }
}
