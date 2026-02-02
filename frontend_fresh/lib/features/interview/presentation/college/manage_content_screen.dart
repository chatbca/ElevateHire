import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import '../interview_providers.dart';

class ManageContentScreen extends ConsumerStatefulWidget {
  const ManageContentScreen({super.key});

  @override
  ConsumerState<ManageContentScreen> createState() =>
      _ManageContentScreenState();
}

class _ManageContentScreenState extends ConsumerState<ManageContentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _titleController = TextEditingController();
  final _urlController = TextEditingController(); // For YouTube/Link
  final _descriptionController = TextEditingController();

  String? _selectedCategoryId;
  bool _isLoading = false;
  PlatformFile? _selectedFile; // Changed from File to PlatformFile
  String? _selectedFileName;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _urlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickFile(List<String> validExtensions) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: validExtensions,
      withData: true, // Required for Web to get bytes
    );

    if (result != null) {
      if (mounted) {
        setState(() {
          _selectedFile = result.files.first;
          _selectedFileName = result.files.first.name;
        });
      }
    }
  }

  Future<void> _uploadContent() async {
    // ... validation ...
    if (_titleController.text.isEmpty || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String type;
      String contentUrl = '';

      switch (_tabController.index) {
        case 0: // YouTube
          type = 'YouTube';
          contentUrl = _urlController.text;
          if (contentUrl.isEmpty) throw "URL is required";
          break;
        case 1: // Upload Video
          type = 'Video';
          if (_selectedFile == null) throw "Video file is selected";
          final safeFileName = _selectedFileName?.replaceAll(
            RegExp(r'[^a-zA-Z0-9._-]'),
            '_',
          );
          final path =
              'videos/${DateTime.now().millisecondsSinceEpoch}_$safeFileName';

          try {
            if (_selectedFile!.bytes != null) {
              await Supabase.instance.client.storage
                  .from('interview-videos')
                  .uploadBinary(
                    path,
                    _selectedFile!.bytes!,
                    fileOptions: const FileOptions(upsert: true),
                  );
            } else if (_selectedFile!.path != null) {
              await Supabase.instance.client.storage
                  .from('interview-videos')
                  .upload(
                    path,
                    File(_selectedFile!.path!),
                    fileOptions: const FileOptions(upsert: true),
                  );
            }
          } catch (e) {
            debugPrint("UPLOAD ERROR (Video): $e");
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Upload Failed: $e"),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return;
          }
          contentUrl = path;
          break;

        case 2: // Upload PDF
          type = 'PDF';
          if (_selectedFile == null) throw "PDF file is selected";
          final safeFileName = _selectedFileName?.replaceAll(
            RegExp(r'[^a-zA-Z0-9._-]'),
            '_',
          );
          final path =
              'pdfs/${DateTime.now().millisecondsSinceEpoch}_$safeFileName';

          try {
            if (_selectedFile!.bytes != null) {
              await Supabase.instance.client.storage
                  .from('interview-videos')
                  .uploadBinary(
                    path,
                    _selectedFile!.bytes!,
                    fileOptions: const FileOptions(upsert: true),
                  );
            } else if (_selectedFile!.path != null) {
              await Supabase.instance.client.storage
                  .from('interview-videos')
                  .upload(
                    path,
                    File(_selectedFile!.path!),
                    fileOptions: const FileOptions(upsert: true),
                  );
            }
          } catch (e) {
            debugPrint("UPLOAD ERROR (PDF): $e");
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Upload Failed: $e"),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return;
          }
          contentUrl = path;
          break;
        default:
          return;
      }

      await Supabase.instance.client.from('interview_learning_content').insert({
        'category_id': _selectedCategoryId,
        'title': _titleController.text,
        'description': _descriptionController.text,
        'type': type,
        'content_url': contentUrl,
      });

      ref.invalidate(
        learningContentProvider(_selectedCategoryId!),
      ); // Refresh List

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Content uploaded successfully!')),
        );
        // Do NOT pop, so they can add more or see the list
        _titleController.clear();
        _descriptionController.clear();
        _urlController.clear();
        setState(() {
          _selectedFile = null;
          _selectedFileName = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(interviewCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Learning Content"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.link), text: "YouTube Link"),
            Tab(icon: Icon(Icons.video_library), text: "Upload Video"),
            Tab(icon: Icon(Icons.picture_as_pdf), text: "Upload PDF"),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category Dropdown
              categoriesAsync.when(
                data: (categories) => DropdownButtonFormField<String>(
                  value: _selectedCategoryId,
                  hint: const Text("Select Category"),
                  items: categories
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedCategoryId = val),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: "Filter / Target Category",
                  ),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text("Error loading categories: $e"),
              ),
              const SizedBox(height: 24),

              // --- UPLOAD SECTION ---
              Text(
                "Add New Content",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: "Title",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _descriptionController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: "Description (Optional)",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 180,
                        child: Column(
                          children: [
                            TabBar(
                              controller: _tabController,
                              labelColor: Colors.blue,
                              unselectedLabelColor: Colors.grey,
                              tabs: const [
                                Tab(icon: Icon(Icons.link), text: "YouTube"),
                                Tab(
                                  icon: Icon(Icons.video_library),
                                  text: "Video",
                                ),
                                Tab(
                                  icon: Icon(Icons.picture_as_pdf),
                                  text: "PDF",
                                ),
                              ],
                            ),
                            Expanded(
                              child: TabBarView(
                                controller: _tabController,
                                children: [
                                  // YouTube
                                  Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: TextField(
                                      controller: _urlController,
                                      decoration: const InputDecoration(
                                        labelText: "YouTube URL",
                                        border: OutlineInputBorder(),
                                        prefixIcon: Icon(Icons.link),
                                      ),
                                    ),
                                  ),
                                  // Video Upload
                                  Center(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _pickFile(['mp4', 'mov', 'avi']),
                                      icon: const Icon(Icons.upload_file),
                                      label: Text(
                                        _selectedFileName ??
                                            "Choose Video File",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  // PDF Upload
                                  Center(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _pickFile(['pdf']),
                                      icon: const Icon(Icons.upload_file),
                                      label: Text(
                                        _selectedFileName ?? "Choose PDF File",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _uploadContent,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[800],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text("Upload Content"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // --- LIST SECTION ---
              Text(
                "Existing Content",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Divider(),
              if (_selectedCategoryId != null)
                _buildContentList(_selectedCategoryId!)
              else
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text("Select a category to view/edit content."),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentList(String categoryId) {
    final contentAsync = ref.watch(learningContentProvider(categoryId));

    return contentAsync.when(
      data: (contents) {
        if (contents.isEmpty) {
          return const Center(child: Text("No content in this category."));
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: contents.length,
          itemBuilder: (context, index) {
            final item = contents[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  item.type == 'Video' || item.type == 'YouTube'
                      ? Icons.play_circle
                      : Icons.article,
                  color: Colors.blueGrey,
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(item.type),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteContent(item.id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text("Error: $e"),
    );
  }

  Future<void> _deleteContent(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Content?"),
        content: const Text("This cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        await ref.read(interviewRepositoryProvider).deleteLearningContent(id);
        // Refresh provider
        ref.invalidate(
          learningContentProvider(_selectedCategoryId!),
        ); // Force refresh
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Deleted.")));
      } catch (e) {
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error: $e")));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }
}
