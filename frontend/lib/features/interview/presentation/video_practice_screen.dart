import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:video_player/video_player.dart';
import 'package:google_fonts/google_fonts.dart';
import 'interview_providers.dart';
import '../domain/interview_models.dart';
import 'interview_result_screen.dart';

class VideoPracticeScreen extends ConsumerStatefulWidget {
  final InterviewQuestion question;
  final String categoryName;

  // Mock Mode Props
  final bool isEmbedded;
  final String? mockAttemptId;
  final Function(InterviewAttempt)? onNext;

  const VideoPracticeScreen({
    super.key,
    required this.question,
    required this.categoryName,
    this.isEmbedded = false,
    this.mockAttemptId,
    this.onNext,
  });

  @override
  ConsumerState<VideoPracticeScreen> createState() =>
      _VideoPracticeScreenState();
}

class _VideoPracticeScreenState extends ConsumerState<VideoPracticeScreen> {
  CameraController? _cameraController;
  VideoPlayerController? _videoController;

  // State Variables
  bool _isRecording = false;
  bool _isProcessing = false;
  int _secondsRecorded = 0;
  Timer? _timer;
  XFile? _videoFile;
  bool _isCameraInitialized = false;

  // Speech To Text
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';
  String _statusMessage = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _initSpeech();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _videoController?.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    // Defer STT init until needed or just check availability
    try {
      // DISABLED: Conflicting with Video Audio on Web.
      _speechEnabled = false; // Force disabled
      if (mounted) {
        setState(() {
          // Don't show "Tap record" yet if camera isn't ready
          if (_isCameraInitialized) _statusMessage = 'Tap record to start';
        });
      }
    } catch (e) {
      debugPrint("STT Init Critical Error: $e");
    }
  }

  Future<void> _initializeCamera() async {
    try {
      // Explicitly request permissions on Web/Mobile
      if (!kIsWeb) {
        await [Permission.camera, Permission.microphone].request();
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _statusMessage = "No camera found");
        return;
      }

      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: true,
      );

      await _cameraController!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
          if (_speechEnabled) _statusMessage = 'Tap record to start';
        });

        // AUTO-START for Mock Mode
        if (widget.isEmbedded) {
          _startRecording();
        }
      }
    } catch (e) {
      debugPrint("Camera Init Error: $e");
      if (mounted) setState(() => _statusMessage = "Camera Error: $e");
    }
  }

  void _startRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized)
      return;

    try {
      // 1. Start Camera Recording FIRST (Priority)
      // Web specific: Prepare for recording to ensure audio track is mixed
      if (kIsWeb) {
        try {
          await _cameraController!.prepareForVideoRecording();
        } catch (e) {
          debugPrint("Prepare for recording error (non-fatal): $e");
        }
      }

      await _cameraController!.startVideoRecording();

      // 2. Wait a brief moment for camera to lock resources
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        setState(() {
          _isRecording = true;
          _secondsRecorded = 0;
          _statusMessage = 'Recording...';
        });
      }

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          setState(() => _secondsRecorded++);
        } else {
          timer.cancel(); // Safety check
        }
      });
    } catch (e) {
      debugPrint("Start Recording Error: $e");
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Recording Error: $e")));
    }
  }

  void _stopRecording() async {
    if (_cameraController == null) return; // Guard

    try {
      _timer?.cancel();

      // Stop STT
      if (_speechEnabled) {
        await _speechToText.stop();
      }

      final file = await _cameraController!.stopVideoRecording();

      if (mounted) {
        setState(() {
          _isRecording = false;
          _videoFile = file;
          _statusMessage = 'Review your answer';
        });
        _initializeVideoPlayer(file);
      }
    } catch (e) {
      debugPrint("Stop Recording Error: $e");
    }
  }

  Future<void> _initializeVideoPlayer(XFile file) async {
    try {
      if (kIsWeb) {
        _videoController = VideoPlayerController.networkUrl(
          Uri.parse(file.path),
        );
      } else {
        _videoController = VideoPlayerController.file(File(file.path));
      }
      await _videoController!.initialize();
      if (!mounted) return;

      await _videoController!.setVolume(1.0);
      if (!mounted) return;

      await _videoController!.setLooping(true);
      if (!mounted) return;

      await _videoController!.play();
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Video Review Init Error: $e");
    }
  }

  Future<void> _submitInterview() async {
    if (_videoFile == null) return;

    setState(() => _isProcessing = true);

    try {
      final repo = ref.read(interviewRepositoryProvider);

      // 1. Upload Video
      final videoPath = await repo.uploadVideo(_videoFile!);

      // 2. Submit to Backend
      final finalTranscript = _lastWords.isEmpty
          ? "No audio transcript captured."
          : _lastWords;

      final attempt = await repo.submitInterview(
        questionId: widget.question.id,
        videoPath: videoPath,
        duration: _secondsRecorded,
        categoryName: widget.categoryName,
        transcript: finalTranscript,
        mockAttemptId: widget.mockAttemptId,
      );

      if (mounted) {
        if (widget.isEmbedded && widget.onNext != null) {
          // Mock Flow
          widget.onNext!(attempt);
        } else {
          // Standard Flow
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => InterviewResultScreen(attempt: attempt),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _reset() {
    _videoController?.dispose();
    if (mounted) {
      setState(() {
        _videoController = null;
        _videoFile = null;
        _secondsRecorded = 0;
        _lastWords = '';
        _statusMessage = 'Tap record to start';
      });
    }
  }

  String _formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(_statusMessage, style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Camera Preview or Video Playback
          if (_videoFile == null)
            CameraPreview(_cameraController!)
          else if (_videoController != null &&
              _videoController!.value.isInitialized)
            AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: VideoPlayer(_videoController!),
            ),

          // 2. Translucent Overlay
          Container(color: Colors.black38),

          // 3. Question Card
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      widget.question.questionText,
                      style: GoogleFonts.poppins(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_isRecording)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          "Recording... (Audio Only)",
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: TextField(
                          onChanged: (val) => _lastWords = val,
                          decoration: const InputDecoration(
                            hintText:
                                "Add key notes about your answer (Optional)...",
                            border: OutlineInputBorder(),
                            isDense: true,
                            contentPadding: EdgeInsets.all(12),
                          ),
                          maxLines: 3,
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // 4. Controls
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                if (_isRecording)
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _formatDuration(_secondsRecorded),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (widget.isEmbedded) ...[
                      // MOCK MODE CONTROLS (Simplifed)
                      if (_isProcessing)
                        const CircularProgressIndicator(color: Colors.white)
                      else
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                // Stop & Submit Sequence
                                setState(() => _isProcessing = true);
                                try {
                                  var file = await _cameraController
                                      ?.stopVideoRecording();
                                  _videoFile = file;
                                  // No Review. Direct Upload.
                                  await _submitInterview();
                                } catch (e) {
                                  debugPrint("Mock Next Error: $e");
                                } finally {
                                  if (mounted)
                                    setState(() => _isProcessing = false);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              icon: const Icon(Icons.arrow_forward),
                              label: const Text(
                                "Next Question",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ] else ...[
                      // STANDARD MODE CONTROLS
                      // Retry Button
                      if (_videoFile != null && !_isProcessing)
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: const Icon(
                              Icons.refresh,
                              color: Colors.black,
                            ),
                            onPressed: _reset,
                          ),
                        )
                      else
                        const SizedBox(width: 56), // Spacer
                      // Record / Stop / Submit Action Button
                      if (_isProcessing)
                        const CircularProgressIndicator(color: Colors.white)
                      else if (_videoFile == null)
                        GestureDetector(
                          onTap: _isRecording
                              ? _stopRecording
                              : _startRecording,
                          child: Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              color: _isRecording ? Colors.red : Colors.white24,
                            ),
                            child: Icon(
                              _isRecording ? Icons.stop : Icons.videocam,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                        )
                      else
                        FloatingActionButton.extended(
                          onPressed: _submitInterview,
                          backgroundColor: Colors.green,
                          icon: const Icon(Icons.check),
                          label: const Text('Submit'),
                        ),

                      const SizedBox(width: 56), // Spacer
                    ],
                  ],
                ),

                // Helper Text
                if (!_isRecording && _videoFile == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _statusMessage,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Back Button (Only if not embedded)
          if (!widget.isEmbedded)
            Positioned(
              top: 40,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
        ],
      ),
    );
  }
}
