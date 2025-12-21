import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/resume_repository.dart';
import '../domain/resume_template.dart';
import '../domain/resume_model.dart';
import '../../profile/data/profile_repository.dart';

class ResumeEditorScreen extends ConsumerStatefulWidget {
  final String templateId;

  const ResumeEditorScreen({super.key, required this.templateId});

  @override
  ConsumerState<ResumeEditorScreen> createState() => _ResumeEditorScreenState();
}

class _ResumeEditorScreenState extends ConsumerState<ResumeEditorScreen> {
  late ResumeTemplate _template;
  late ResumeData _resumeData;
  bool _isLoading = true;
  bool _isSaving = false;

  // Controllers are difficult to sync with complex nested data.
  // We will simpler approach: Update _resumeData directly and call setState.
  // For text fields, we need controllers to avoid losing focus/cursor.
  // To simplify, we will rebuild the PDF on focus lost or debounced,
  // but for now, let's use onChanged for immediate feedback if possible,
  // or a manual "Refresh" button if performance causes issues.
  // Given we are on Web/Desktop, performance should be okay for small text updates.

  @override
  void initState() {
    super.initState();
    _template = ResumeRepository().getTemplateById(widget.templateId);
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    // 1. Try to load existing resume for this user
    final savedResumes = await ResumeRepository().getResumes(userId);
    if (savedResumes.isNotEmpty) {
      _resumeData = savedResumes.first;
      // If switching templates, we just update the templateId
      _resumeData.templateId = widget.templateId;
    } else {
      // 2. If no resume, create new from Profile
      _resumeData = ResumeData.empty(userId);
      _resumeData.templateId = widget.templateId;

      try {
        final profile = await ProfileRepository(
          Supabase.instance.client,
        ).getStudentProfile(userId);
        if (profile != null) {
          // Pre-fill from profile
          // Note: This depends on what fields are available in profile.
          // Based on previous files, we have: phone, skills.
          // We might also have metadata from auth user for email/name
          final user = Supabase.instance.client.auth.currentUser;
          _resumeData.personalDetails.email = user?.email ?? '';
          _resumeData.personalDetails.fullName =
              user?.userMetadata?['full_name'] ?? '';
          _resumeData.personalDetails.phone = profile['phone'] ?? '';

          if (profile['skills'] != null) {
            _resumeData.skills = List<String>.from(profile['skills']);
          }
        }
      } catch (e) {
        debugPrint('Error loading profile for resume: $e');
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format) async {
    return await _template.generatePdf(_resumeData);
  }

  Future<void> _saveResume() async {
    setState(() => _isSaving = true);
    try {
      await ResumeRepository().saveResume(_resumeData);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resume saved successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving resume: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Editing: ${_template.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
            tooltip: 'Refresh Preview',
          ),
          FilledButton.icon(
            onPressed: _isSaving ? null : _saveResume,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save),
            label: const Text('Save Draft'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Row(
        children: [
          // Left Side: Editor Form
          Expanded(
            flex: 4,
            child: Container(
              color: Colors.grey[50], // Slight contrast
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  _buildSectionTitle('Personal Details'),
                  _buildTextField(
                    label: 'Full Name',
                    initialValue: _resumeData.personalDetails.fullName,
                    onChanged: (v) => _resumeData.personalDetails.fullName = v,
                  ),
                  _buildTextField(
                    label: 'Email',
                    initialValue: _resumeData.personalDetails.email,
                    onChanged: (v) => _resumeData.personalDetails.email = v,
                  ),
                  _buildTextField(
                    label: 'Phone',
                    initialValue: _resumeData.personalDetails.phone,
                    onChanged: (v) => _resumeData.personalDetails.phone = v,
                  ),
                  _buildTextField(
                    label: 'LinkedIn URL',
                    initialValue: _resumeData.personalDetails.linkedinUrl ?? '',
                    onChanged: (v) =>
                        _resumeData.personalDetails.linkedinUrl = v,
                  ),

                  const SizedBox(height: 24),
                  _buildSectionTitle('Summary'),
                  _buildTextField(
                    label: 'Professional Summary',
                    initialValue: _resumeData.summary,
                    maxLines: 4,
                    onChanged: (v) => _resumeData.summary = v,
                  ),

                  const SizedBox(height: 24),
                  _buildSectionTitle('Skills'),
                  _buildTextField(
                    label: 'Skills (comma separated)',
                    initialValue: _resumeData.skills.join(', '),
                    onChanged: (v) {
                      if (v.isEmpty) {
                        _resumeData.skills = [];
                      } else {
                        _resumeData.skills = v
                            .split(',')
                            .map((e) => e.trim())
                            .toList();
                      }
                    },
                  ),

                  const SizedBox(height: 24),
                  _buildSectionHeader('Experience', () {
                    setState(() {
                      _resumeData.experience.add(
                        ExperienceItem(
                          jobTitle: 'New Role',
                          company: 'Company Name',
                          startDate: '2023',
                          endDate: 'Present',
                          description: 'Description...',
                          isCurrent: true,
                        ),
                      );
                    });
                  }),
                  ..._resumeData.experience.asMap().entries.map((entry) {
                    final index = entry.key;
                    final exp = entry.value;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _resumeData.experience.removeAt(index);
                                    });
                                  },
                                ),
                              ],
                            ),
                            _buildTextField(
                              label: 'Job Title',
                              initialValue: exp.jobTitle,
                              onChanged: (v) => exp.jobTitle = v,
                            ),
                            _buildTextField(
                              label: 'Company',
                              initialValue: exp.company,
                              onChanged: (v) => exp.company = v,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    label: 'Start Date',
                                    initialValue: exp.startDate,
                                    onChanged: (v) => exp.startDate = v,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildTextField(
                                    label: 'End Date',
                                    initialValue: exp.endDate,
                                    onChanged: (v) => exp.endDate = v,
                                  ),
                                ),
                              ],
                            ),
                            CheckboxListTile(
                              title: const Text('I currently work here'),
                              value: exp.isCurrent,
                              onChanged: (v) {
                                setState(() {
                                  exp.isCurrent = v ?? false;
                                });
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                            ),
                            _buildTextField(
                              label: 'Description',
                              initialValue: exp.description,
                              maxLines: 3,
                              onChanged: (v) => exp.description = v,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 24),
                  _buildSectionHeader('Education', () {
                    setState(() {
                      _resumeData.education.add(
                        EducationItem(
                          degree: 'Degree',
                          school: 'University',
                          startDate: '2019',
                          endDate: '2023',
                        ),
                      );
                    });
                  }),
                  ..._resumeData.education.asMap().entries.map((entry) {
                    final index = entry.key;
                    final edu = entry.value;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _resumeData.education.removeAt(index);
                                    });
                                  },
                                ),
                              ],
                            ),
                            _buildTextField(
                              label: 'Degree',
                              initialValue: edu.degree,
                              onChanged: (v) => edu.degree = v,
                            ),
                            _buildTextField(
                              label: 'School/University',
                              initialValue: edu.school,
                              onChanged: (v) => edu.school = v,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTextField(
                                    label: 'Start Date',
                                    initialValue: edu.startDate,
                                    onChanged: (v) => edu.startDate = v,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildTextField(
                                    label: 'End Date',
                                    initialValue: edu.endDate,
                                    onChanged: (v) => edu.endDate = v,
                                  ),
                                ),
                              ],
                            ),
                            _buildTextField(
                              label: 'Grade/CGPA (Optional)',
                              initialValue: edu.grade ?? '',
                              onChanged: (v) => edu.grade = v,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          // Right Side: Live Preview
          Expanded(
            flex: 5,
            child: Container(
              color: Colors.grey[200],
              child: PdfPreview(
                build: (format) => _generatePdf(format),
                canChangeOrientation: false,
                canChangePageFormat: false,
                loadingWidget: const Center(child: CircularProgressIndicator()),
                pdfFileName:
                    'Resume_${_resumeData.personalDetails.fullName.replaceAll(' ', '_')}.pdf',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onAdd) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
        TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: const Text('Add'),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String initialValue,
    required Function(String) onChanged,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        initialValue: initialValue,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        maxLines: maxLines,
        onChanged: (value) {
          onChanged(value);
          // Optional: Trigger preview refresh on every keystroke or locally managed
          // _refreshPreview();
          // NOTE: Recreating PDF on every keystroke is heavy.
          // Better to let user click "Refresh" or rely on focus loss if we used controllers.
          // For now, let's NOT auto-refresh to assume better performance,
          // but we can add a simple debounce if needed.
          // However, PdfPreview widget often has its own debounce/loading.
          // Let's try basic auto-refresh bysetState if it's not too slow.
          // setState(() {});
        },
      ),
    );
  }
}
