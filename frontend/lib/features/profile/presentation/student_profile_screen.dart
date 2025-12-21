import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'profile_controller.dart';

class StudentProfileScreen extends ConsumerStatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  ConsumerState<StudentProfileScreen> createState() =>
      _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _collegeIdController = TextEditingController();
  final _departmentController = TextEditingController();
  final _cgpaController = TextEditingController();
  final _skillsController = TextEditingController();
  String? _resumeUrl;

  @override
  void dispose() {
    _phoneController.dispose();
    _collegeIdController.dispose();
    _departmentController.dispose();
    _cgpaController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId != null) {
      final profile = await ref.read(studentProfileProvider(userId).future);
      if (profile != null) {
        setState(() {
          _phoneController.text = profile['phone'] ?? '';
          _collegeIdController.text = profile['college_id'] ?? '';
          _departmentController.text = profile['department'] ?? '';
          _cgpaController.text = profile['cgpa']?.toString() ?? '';
          _skillsController.text =
              (profile['skills'] as List?)?.join(', ') ?? '';
          _resumeUrl = profile['resume_url'];
        });
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      final skills = _skillsController.text
          .split(',')
          .map((e) => e.trim())
          .toList();

      await ref
          .read(profileControllerProvider.notifier)
          .updateProfile(
            userId: userId,
            phone: _phoneController.text.trim(),
            collegeId: _collegeIdController.text.trim(),
            department: _departmentController.text.trim(),
            cgpa: double.tryParse(_cgpaController.text.trim()) ?? 0.0,
            skills: skills,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    }
  }

  Future<void> _pickAndUploadResume() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: true, // Important for Web
    );

    if (result != null && result.files.single.bytes != null) {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      final fileBytes = result.files.single.bytes!;
      final fileExtension = result.files.single.extension ?? 'pdf';

      await ref
          .read(profileControllerProvider.notifier)
          .uploadResume(
            userId: userId,
            fileBytes: fileBytes,
            fileExtension: fileExtension,
          );

      // Refresh profile to get the new URL
      await _loadProfile();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resume uploaded successfully!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Student Details',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) => value!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _collegeIdController,
                decoration: const InputDecoration(
                  labelText: 'College ID / Roll No',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (value) => value!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _departmentController,
                decoration: const InputDecoration(
                  labelText: 'Department (e.g., CSE)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                validator: (value) => value!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cgpaController,
                decoration: const InputDecoration(
                  labelText: 'CGPA',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.grade_outlined),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  if (double.tryParse(value) == null) return 'Invalid Number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _skillsController,
                decoration: const InputDecoration(
                  labelText: 'Skills (comma separated)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.code_outlined),
                  hintText: 'Java, Python, Flutter',
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Resume',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (_resumeUrl != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.description, color: Colors.red),
                    title: const Text('Current Resume'),
                    subtitle: Text(_resumeUrl!.split('/').last),
                    trailing: const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: profileState.isLoading ? null : _pickAndUploadResume,
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload Resume (PDF/DOC)'),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: profileState.isLoading ? null : _saveProfile,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: profileState.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
