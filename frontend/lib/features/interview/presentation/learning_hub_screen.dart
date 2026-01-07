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
      // Use in-app PDF viewer dialog with the new Signed URL
      showDialog(
        context: context,
        builder: (_) => Dialog(
          insetPadding: EdgeInsets.all(24),
          child: Stack(
            children: [
              SfPdfViewer.network(url),
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ],
          ),
        ),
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
