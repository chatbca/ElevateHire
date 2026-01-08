import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/interview_models.dart';

class InterviewResultScreen extends StatefulWidget {
  final InterviewAttempt attempt;

  const InterviewResultScreen({super.key, required this.attempt});

  @override
  State<InterviewResultScreen> createState() => _InterviewResultScreenState();
}

class _InterviewResultScreenState extends State<InterviewResultScreen> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _hasError = false;
  bool _isLoadingVideo = true;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    // If no video URL, stop loading
    if (widget.attempt.videoUrl == null || widget.attempt.videoUrl!.isEmpty) {
      if (mounted) setState(() => _isLoadingVideo = false);
      return;
    }

    try {
      String videoUrl = widget.attempt.videoUrl!;

      // If it looks like a relative path (not starting with http), try to sign it
      if (!videoUrl.startsWith('http')) {
        try {
          videoUrl = await Supabase.instance.client.storage
              .from('interview-videos') // Verify bucket name matches repository
              .createSignedUrl(widget.attempt.videoUrl!, 3600);
        } catch (e) {
          debugPrint("Error signing URL: $e");
          // If signing fails, we might try public URL or just fail
          // Failing gracefully
          throw Exception("Could not sign video URL");
        }
      }

      _videoController = VideoPlayerController.networkUrl(Uri.parse(videoUrl));

      await _videoController!.initialize();
      if (!mounted) return; // EXIT IF DISPOSED

      await _videoController!.setVolume(1.0);
      if (!mounted) return;

      await _videoController!.setLooping(true);
      if (!mounted) return;

      setState(() {
        _isVideoInitialized = true;
        _isLoadingVideo = false;
      });
    } catch (e) {
      debugPrint("Video Init Error: $e");
      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoadingVideo = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Safely extract scores
    final scoreData = widget.attempt.scoreJson;
    final totalScore = scoreData['total'] != null
        ? (scoreData['total'] as num).toInt()
        : 0;
    final feedback = widget.attempt.aiFeedback;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Session Result',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // Pop all screens until we're back to a stable screen (like landing or practice arena)
            int count = 0;
            Navigator.popUntil(context, (route) {
              return count++ >= 2 || route.isFirst;
            });
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // --- Video Player Section ---
            if (_isVideoInitialized && _videoController != null)
              Container(
                height: 220,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.black,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: _videoController!.value.aspectRatio,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        VideoPlayer(_videoController!),
                        // Play/Pause Overlay
                        Container(
                          color: Colors.black26,
                          child: Center(
                            child: IconButton(
                              iconSize: 64,
                              icon: Icon(
                                _videoController!.value.isPlaying
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_filled,
                                color: Colors.white.withOpacity(0.9),
                              ),
                              onPressed: () {
                                setState(() {
                                  _videoController!.value.isPlaying
                                      ? _videoController!.pause()
                                      : _videoController!.play();
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (_hasError)
              Container(
                height: 200,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.videocam_off,
                      size: 48,
                      color: Colors.red.shade300,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Video Unavailable",
                      style: GoogleFonts.poppins(
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      kIsWeb
                          ? "Check browser format support"
                          : "File not found",
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.red.shade800,
                      ),
                    ),
                  ],
                ),
              )
            else if (_isLoadingVideo)
              Container(
                height: 200,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),

            // --- Score Circle ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildScoreCircle(
                  totalScore,
                  "AI Score",
                  _getScoreColor(totalScore),
                ),

                // Faculty Score if available
                if (widget.attempt.facultyScore != null) ...[
                  const SizedBox(width: 32),
                  _buildScoreCircle(
                    widget.attempt.facultyScore!,
                    "Faculty Score",
                    Colors.blueAccent,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 30),

            // --- Breakdown (AI) ---
            Card(
              elevation: 0,
              color: Colors.grey.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      "AI Assessment Breakdown",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildScoreRow(
                      'Content Relevance',
                      _extractScore(scoreData, 'content'),
                      10,
                    ),
                    const Divider(),
                    _buildScoreRow(
                      'Confidence',
                      _extractScore(scoreData, 'confidence'),
                      10,
                    ),
                    const Divider(),
                    _buildScoreRow(
                      'Structure',
                      _extractScore(scoreData, 'structure'),
                      10,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // --- AI Feedback ---
            _buildFeedbackCard(
              "AI Feedback",
              Icons.auto_awesome,
              Colors.purple,
              feedback,
            ),
            const SizedBox(height: 16),

            // --- Faculty Feedback ---
            if (widget.attempt.facultyFeedback != null &&
                widget.attempt.facultyFeedback!.isNotEmpty)
              _buildFeedbackCard(
                "Faculty Feedback",
                Icons.rate_review,
                Colors.blue,
                widget.attempt.facultyFeedback!,
              ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  int _extractScore(Map<String, dynamic> json, String key) {
    if (json[key] == null) return 0;
    return (json[key] as num).toInt();
  }

  Widget _buildScoreCircle(int score, String label, Color color) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 100,
          height: 100,
          child: CircularProgressIndicator(
            value: score / 100, // Assuming score is out of 100
            strokeWidth: 8,
            backgroundColor: color.withOpacity(0.1),
            color: color,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$score',
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeedbackCard(
    String title,
    IconData icon,
    Color color,
    String content,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.04), // Very light tint
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: GoogleFonts.poppins(
              fontSize: 14,
              height: 1.5,
              color: Colors.blueGrey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreRow(String label, int value, int total) {
    // Convert 1-10 scale to progress bar or text? The prompt implies /100 in logic, but /10 in display sometimes.
    // Let's assume input value is 1-10.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey.shade700,
            ),
          ),
          Row(
            children: [
              Text(
                '$value',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                '/$total',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }
}
