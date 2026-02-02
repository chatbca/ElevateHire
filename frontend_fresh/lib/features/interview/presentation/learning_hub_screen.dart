import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Added missing import
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'interview_providers.dart';
import '../domain/interview_models.dart';
import 'student/student_mocks_screen.dart';

class LearningHubScreen extends ConsumerStatefulWidget {
  const LearningHubScreen({super.key});

  @override
  ConsumerState<LearningHubScreen> createState() => _LearningHubScreenState();
}

class _LearningHubScreenState extends ConsumerState<LearningHubScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(interviewCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Learning Hub',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StudentMocksScreen()),
              );
            },
            icon: const Icon(Icons.assignment_turned_in, color: Colors.blue),
            label: Text(
              "Mock Exams",
              style: GoogleFonts.poppins(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty)
            return const Center(child: Text('No categories found'));

          // Initialize tab controller if needed or key changed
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
                tabs: categories.map((c) => Tab(text: c.name)).toList(),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: categories
                      .map((c) => _ContentList(categoryId: c.id))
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

class _ContentList extends ConsumerWidget {
  final String categoryId;
  const _ContentList({required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contentAsync = ref.watch(learningContentProvider(categoryId));

    return contentAsync.when(
      data: (contents) {
        if (contents.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.library_books_outlined,
                  size: 64,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No content available yet.',
                  style: GoogleFonts.poppins(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: contents.length,
          itemBuilder: (context, index) {
            final item = contents[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ExpansionTile(
                leading: _buildIcon(item.type),
                title: Text(
                  item.title,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  item.type,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                childrenPadding: const EdgeInsets.all(16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.description != null &&
                      item.description!.isNotEmpty) ...[
                    Text(
                      "Description:",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description!,
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openContent(context, item),
                      icon: Icon(_getActionIcon(item.type)),
                      label: Text(_getActionLabel(item.type)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[50],
                        foregroundColor: Colors.blue[800],
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error loading content')),
    );
  }

  IconData _getActionIcon(String type) {
    if (type == 'YouTube' || type == 'Video') return Icons.play_arrow;
    if (type == 'PDF') return Icons.visibility;
    return Icons.open_in_new;
  }

  String _getActionLabel(String type) {
    if (type == 'YouTube' || type == 'Video') return "Watch Video";
    if (type == 'PDF') return "View PDF";
    return "Open Link";
  }

  Widget _buildIcon(String type) {
    IconData icon;
    Color color;
    switch (type) {
      case 'Video':
      case 'YouTube':
        icon = Icons.play_circle_fill;
        color = Colors.red;
        break;
      case 'PDF':
        icon = Icons.picture_as_pdf;
        color = Colors.red.shade900;
        break;
      case 'Article':
      default:
        icon = Icons.article;
        color = Colors.blue;
    }
    return Icon(icon, color: color, size: 32);
  }

  Future<void> _openContent(BuildContext context, LearningContent item) async {
    String url = item.url;
    debugPrint("DEBUG: Opening Content. Type: ${item.type}, Path: $url");

    // Convert Storage Path to Signed URL if needed
    if (!url.startsWith('http')) {
      try {
        debugPrint("DEBUG: Generating signed URL for path: $url");
        // Assuming 'interview-videos' bucket as used in upload
        url = await Supabase.instance.client.storage
            .from('interview-videos')
            .createSignedUrl(item.url, 3600); // 1 hour expiry
        debugPrint("DEBUG: Generated Signed URL: $url");
      } catch (e) {
        debugPrint("DEBUG: Signed URL Gen Error: $e");
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Could not resolve file: $e"),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
    } else {
      debugPrint("DEBUG: URL is already http: $url");
    }

    if (!context.mounted) return;

    if (item.type == 'YouTube') {
      String? videoId;
      try {
        if (url.contains("youtu.be/")) {
          videoId = url.split("youtu.be/")[1];
        } else if (url.contains("v=")) {
          videoId = url.split("v=")[1].split("&")[0];
        } else if (url.contains("youtube.com/embed/")) {
          videoId = url.split("youtube.com/embed/")[1];
        }
        // Clean up ID
        if (videoId != null && videoId.contains("?")) {
          videoId = videoId.split("?")[0];
        }
      } catch (e) {
        debugPrint("Error extracting YouTube ID: $e");
      }

      if (videoId != null) {
        showDialog(
          context: context,
          builder: (_) => _YouTubePlayerDialog(videoId: videoId!),
        );
      } else {
        _launchUrl(url);
      }
    } else if (item.type == 'PDF') {
      // Use Robust In-App Viewer (Download Bytes first to avoid CORS)
      showDialog(
        context: context,
        builder: (_) => _PdfViewerDialog(path: item.url),
      );
    } else if (item.type == 'Video') {
      // Use in-app Video player
      showDialog(
        context: context,
        builder: (ctx) => _VideoPlayerDialog(videoUrl: url),
      );
    } else {
      _launchUrl(url);
    }
  }

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _YouTubePlayerDialog extends StatefulWidget {
  final String videoId;
  const _YouTubePlayerDialog({required this.videoId});

  @override
  State<_YouTubePlayerDialog> createState() => _YouTubePlayerDialogState();
}

class _YouTubePlayerDialogState extends State<_YouTubePlayerDialog> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(showFullscreenButton: true),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Center(
        child: _DraggableHeaderWrapper(
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: YoutubePlayer(controller: _controller, aspectRatio: 16 / 9),
          ),
        ),
      ),
    );
  }
}

class _VideoPlayerDialog extends StatefulWidget {
  final String videoUrl;
  const _VideoPlayerDialog({required this.videoUrl});

  @override
  State<_VideoPlayerDialog> createState() => _VideoPlayerDialogState();
}

class _VideoPlayerDialogState extends State<_VideoPlayerDialog> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );
      await _videoPlayerController!.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        aspectRatio: _videoPlayerController!.value.aspectRatio,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              errorMessage,
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
      );
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Video Player Init Error: $e");
      if (mounted) setState(() => _isError = true);
    }
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Center(
        child: _DraggableHeaderWrapper(
          child: _isError
              ? const AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Center(
                    child: Text(
                      "Failed to load video",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                )
              : _chewieController != null &&
                    _chewieController!.videoPlayerController.value.isInitialized
              ? AspectRatio(
                  aspectRatio: _chewieController!
                      .videoPlayerController
                      .value
                      .aspectRatio,
                  child: Chewie(controller: _chewieController!),
                )
              : const AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Center(child: CircularProgressIndicator()),
                ),
        ),
      ),
    );
  }
}

// Reusable Draggable Header Wrapper
class _DraggableHeaderWrapper extends StatelessWidget {
  final Widget child;
  const _DraggableHeaderWrapper({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 800),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black45, blurRadius: 20, spreadRadius: 5),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            color: Colors.grey[900],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.drag_handle, color: Colors.white54, size: 20),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                  tooltip: "Close",
                ),
              ],
            ),
          ),
          // Content
          child,
        ],
      ),
    );
  }
}

class _PdfViewerDialog extends StatefulWidget {
  final String path;
  const _PdfViewerDialog({required this.path});

  @override
  State<_PdfViewerDialog> createState() => _PdfViewerDialogState();
}

class _PdfViewerDialogState extends State<_PdfViewerDialog> {
  Uint8List? _pdfBytes;
  bool _isLoading = true;
  String? _errorMessage;
  String? _signedUrl; // To allow external open on failure

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    try {
      debugPrint("DEBUG: _PdfViewerDialog: Generating Signed URL...");
      // 1. Generate Signed URL first
      _signedUrl = await Supabase.instance.client.storage
          .from('interview-videos')
          .createSignedUrl(widget.path, 3600);

      debugPrint("DEBUG: Signed URL: $_signedUrl");

      // 2. Try to download bytes via HTTP (to catch CORS issues)
      debugPrint("DEBUG: Attempting HTTP GET...");
      final response = await http
          .get(Uri.parse(_signedUrl!))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        debugPrint(
          "DEBUG: Download Success. Size: ${response.bodyBytes.length}",
        );

        // Sanity Check: Is it a PDF?
        final header = String.fromCharCodes(response.bodyBytes.take(5));
        if (header != "%PDF-") {
          debugPrint(
            "WARNING: File header '$header' does not look like a PDF.",
          );
          // We won't throw, just warn, in case some PDFs differ.
        }

        if (mounted) {
          setState(() {
            _pdfBytes = response.bodyBytes;
            _isLoading = false;
          });
        }
      } else {
        throw "HTTP Error: ${response.statusCode}";
      }
    } catch (e) {
      debugPrint("DEBUG: PDF Load Error: $e");
      if (mounted) {
        setState(() {
          _errorMessage = "Could not load In-App.\nError: $e";
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(24),
      child: SizedBox(
        width: 800,
        height: 600,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Row(
                children: [
                  const Text(
                    "Document Viewer",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const Spacer(),
                  if (_signedUrl != null)
                    TextButton.icon(
                      icon: const Icon(Icons.open_in_new),
                      label: const Text("Open in Browser"),
                      onPressed: () => launchUrl(
                        Uri.parse(_signedUrl!),
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text("Preparing secure viewer..."),
                        ],
                      ),
                    )
                  : _errorMessage != null
                  ? Center(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                  : Container(
                      color: Colors.white,
                      child: HtmlWidget(
                        // Iframe embedded solution for Web
                        '<div style="width:100%; height:100%; display:flex; justify-content:center; align-items:center;"><iframe src="$_signedUrl" width="100%" height="100%" frameborder="0"></iframe></div>',
                        key: ValueKey(_signedUrl),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
