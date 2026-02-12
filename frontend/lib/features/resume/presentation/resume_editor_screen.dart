import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';
import '../data/resume_repository.dart';
import '../data/resume_providers.dart';
import 'resume_provider.dart';
import 'widgets/editor_left_panel.dart';
import 'widgets/editor_right_panel.dart';
import 'widgets/resume_canvas.dart';

class ResumeEditorScreen extends ConsumerStatefulWidget {
  final String
  templateId; // Keeps the signature compatible, though templateId is less relevant now as we have a flexible project

  const ResumeEditorScreen({super.key, required this.templateId});

  @override
  ConsumerState<ResumeEditorScreen> createState() => _ResumeEditorScreenState();
}

class _ResumeEditorScreenState extends ConsumerState<ResumeEditorScreen> {
  @override
  void initState() {
    super.initState();
    // Defer state update to next frame to avoid build conflicts
    Future.microtask(() {
      ref
          .read(resumeProjectProvider.notifier)
          .loadProject(
            'new',
            templateId: widget.templateId,
          ); // Pass selected template ID
    });
  }

  @override
  Widget build(BuildContext context) {
    final project = ref.watch(resumeProjectProvider);

    if (project == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(project.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: () {
              // implementation_plan: Undo/Redo logic
            },
          ),
          IconButton(icon: const Icon(Icons.redo), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: 'Save to Profile',
            onPressed: () async {
              try {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Generating and uploading resume...'),
                  ),
                );

                final template = ResumeRepository().getTemplateById(
                  project.design.templateId,
                );
                final bytes = await template.generatePdf(project);

                await ResumeRepository().uploadResume(bytes: bytes);
                // Invalidate resume URL so other screens (Job Listing, Resume Hub) update
                ref.invalidate(resumeUrlProvider);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Resume uploaded to profile successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error uploading resume: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.download),
            tooltip: 'Export',
            onSelected: (value) async {
              if (value == 'pdf') {
                final template = ResumeRepository().getTemplateById(
                  project.design.templateId,
                );
                final bytes = await template.generatePdf(project);
                await Printing.sharePdf(
                  bytes: bytes,
                  filename: '${project.title}.pdf',
                );
              } else if (value == 'docs') {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Export to Docs coming soon!')),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'pdf', child: Text('Download PDF')),
              const PopupMenuItem(
                value: 'docs',
                child: Text('Export to Word (Docx)'),
              ),
            ],
          ),
        ],
      ),
      body: const Row(
        children: [
          EditorLeftPanel(),
          VerticalDivider(width: 1),
          Expanded(child: ResumeCanvas()),
          VerticalDivider(width: 1),
          EditorRightPanel(),
        ],
      ),
    );
  }
}
