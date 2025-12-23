import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/image_service.dart';

class StudentProfileSetupScreen extends ConsumerStatefulWidget {
  const StudentProfileSetupScreen({super.key});

  @override
  ConsumerState<StudentProfileSetupScreen> createState() => _StudentProfileSetupScreenState();
}

class _StudentProfileSetupScreenState extends ConsumerState<StudentProfileSetupScreen> {
  final _pageController = PageController();
  int _currentStep = 0;
  bool _isLoading = false;

  // Profile Photo
  Uint8List? _profileImageBytes;
  String? _profileImageName;
  String? _profilePhotoUrl;
  bool _isUploadingPhoto = false;

  // Personal Details
  final _bioController = TextEditingController();
  final _addressController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _githubController = TextEditingController();
  final _portfolioController = TextEditingController();

  // Skills
  final _skillController = TextEditingController();
  final List<String> _skills = [];
  final List<String> _interests = [];
  final _interestController = TextEditingController();

  // Academic History
  final List<Map<String, dynamic>> _academicHistory = [];
  final _institutionController = TextEditingController();
  final _degreeController = TextEditingController();
  final _fieldController = TextEditingController();
  final _gradeController = TextEditingController();
  final _startYearController = TextEditingController();
  final _endYearController = TextEditingController();

  // Projects
  final List<Map<String, dynamic>> _projects = [];
  final _projectTitleController = TextEditingController();
  final _projectDescController = TextEditingController();
  final _projectTechController = TextEditingController();
  final _projectLinkController = TextEditingController();

  // Achievements
  final List<Map<String, dynamic>> _achievements = [];
  final _achievementTitleController = TextEditingController();
  final _achievementDescController = TextEditingController();
  final _achievementDateController = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _bioController.dispose();
    _addressController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    _portfolioController.dispose();
    _skillController.dispose();
    _interestController.dispose();
    _institutionController.dispose();
    _degreeController.dispose();
    _fieldController.dispose();
    _gradeController.dispose();
    _startYearController.dispose();
    _endYearController.dispose();
    _projectTitleController.dispose();
    _projectDescController.dispose();
    _projectTechController.dispose();
    _projectLinkController.dispose();
    _achievementTitleController.dispose();
    _achievementDescController.dispose();
    _achievementDateController.dispose();
    super.dispose();
  }

  Future<void> _selectProfilePhoto() async {
    // Show image source selection
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Select Profile Photo',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );

    if (source == null) return;

    setState(() {
      _isUploadingPhoto = true;
    });

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      final String? photoUrl = await ImageService().updateProfilePicture(
        user.id,
        source: source,
      );

      if (photoUrl != null) {
        setState(() {
          _profilePhotoUrl = photoUrl;
          _profileImageBytes = null; // Clear old file picker data
          _profileImageName = null;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile photo selected successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to select profile photo'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting profile photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingPhoto = false;
        });
      }
    }
  }

  void _addSkill() {
    final skill = _skillController.text.trim();
    if (skill.isNotEmpty && !_skills.contains(skill)) {
      setState(() {
        _skills.add(skill);
        _skillController.clear();
      });
    }
  }

  void _addInterest() {
    final interest = _interestController.text.trim();
    if (interest.isNotEmpty && !_interests.contains(interest)) {
      setState(() {
        _interests.add(interest);
        _interestController.clear();
      });
    }
  }

  void _addAcademicRecord() {
    if (_institutionController.text.isNotEmpty &&
        _degreeController.text.isNotEmpty &&
        _fieldController.text.isNotEmpty) {
      setState(() {
        _academicHistory.add({
          'institution': _institutionController.text.trim(),
          'degree': _degreeController.text.trim(),
          'field': _fieldController.text.trim(),
          'grade': _gradeController.text.trim(),
          'start_year': _startYearController.text.trim(),
          'end_year': _endYearController.text.trim(),
        });
        _institutionController.clear();
        _degreeController.clear();
        _fieldController.clear();
        _gradeController.clear();
        _startYearController.clear();
        _endYearController.clear();
      });
    }
  }

  void _addProject() {
    if (_projectTitleController.text.isNotEmpty &&
        _projectDescController.text.isNotEmpty) {
      setState(() {
        _projects.add({
          'title': _projectTitleController.text.trim(),
          'description': _projectDescController.text.trim(),
          'technologies': _projectTechController.text.trim(),
          'link': _projectLinkController.text.trim(),
        });
        _projectTitleController.clear();
        _projectDescController.clear();
        _projectTechController.clear();
        _projectLinkController.clear();
      });
    }
  }

  void _addAchievement() {
    if (_achievementTitleController.text.isNotEmpty &&
        _achievementDescController.text.isNotEmpty) {
      setState(() {
        _achievements.add({
          'title': _achievementTitleController.text.trim(),
          'description': _achievementDescController.text.trim(),
          'date': _achievementDateController.text.trim(),
        });
        _achievementTitleController.clear();
        _achievementDescController.clear();
        _achievementDateController.clear();
      });
    }
  }

  void _nextStep() {
    if (_currentStep < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep++);
    } else {
      _saveProfile();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Update profile
      await Supabase.instance.client.from('profiles').update({
        'bio': _bioController.text.trim(),
        'address': _addressController.text.trim(),
        'linkedin_url': _linkedinController.text.trim(),
        'github_url': _githubController.text.trim(),
        'portfolio_url': _portfolioController.text.trim(),
        'profile_photo_url': _profilePhotoUrl, // Use the new field
        'skills': _skills,
        'interests': _interests,
        'academic_history': _academicHistory,
        'projects': _projects,
        'achievements': _achievements,
        'profile_completion': 100,
        'is_profile_complete': true,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', user.id);

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile completed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Navigate to dashboard through AppWrapper for proper routing
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/dashboard',
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildPhotoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Profile Photo',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a profile photo to help others recognize you',
            style: GoogleFonts.outfit(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          
          // Profile Photo Picker
          GestureDetector(
            onTap: _isUploadingPhoto ? null : _selectProfilePhoto,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: (_profilePhotoUrl != null || _profileImageBytes != null) ? Colors.transparent : Colors.grey[100],
                shape: BoxShape.circle,
                border: Border.all(
                  color: (_profilePhotoUrl != null || _profileImageBytes != null) ? AppTheme.primaryColor : Colors.grey[300]!, 
                  width: 2
                ),
              ),
              child: _isUploadingPhoto
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : _profilePhotoUrl != null
                      ? ClipOval(
                          child: Image.network(
                            _profilePhotoUrl!,
                            fit: BoxFit.cover,
                            width: 150,
                            height: 150,
                            errorBuilder: (context, error, stackTrace) {
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    size: 48,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Error loading photo',
                                    style: GoogleFonts.outfit(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        )
                      : _profileImageBytes != null
                          ? ClipOval(
                              child: Image.memory(
                                _profileImageBytes!,
                                fit: BoxFit.cover,
                                width: 150,
                                height: 150,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 48,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Add Photo',
                                  style: GoogleFonts.outfit(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
            ),
          ),
          const SizedBox(height: 24),
          
          if (_profilePhotoUrl != null || _profileImageBytes != null)
            Column(
              children: [
                Text(
                  _profilePhotoUrl != null ? 'Profile photo uploaded' : (_profileImageName ?? 'Selected Image'),
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => setState(() {
                    _profilePhotoUrl = null;
                    _profileImageBytes = null;
                    _profileImageName = null;
                  }),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove Photo'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          
          const SizedBox(height: 32),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[600]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your photo will be visible to recruiters and college administrators',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: Colors.blue[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalDetailsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Details',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tell us more about yourself',
            style: GoogleFonts.outfit(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          
          // Bio
          TextFormField(
            controller: _bioController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Bio',
              hintText: 'Write a brief description about yourself...',
              prefixIcon: Icon(Icons.person_outline_rounded),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          
          // Address
          TextFormField(
            controller: _addressController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Address',
              hintText: 'Enter your current address',
              prefixIcon: Icon(Icons.location_on_outlined),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),
          
          Text(
            'Social Links (Optional)',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          
          // LinkedIn
          TextFormField(
            controller: _linkedinController,
            decoration: const InputDecoration(
              labelText: 'LinkedIn Profile',
              hintText: 'https://linkedin.com/in/yourprofile',
              prefixIcon: Icon(Icons.work_outline_rounded),
            ),
          ),
          const SizedBox(height: 16),
          
          // GitHub
          TextFormField(
            controller: _githubController,
            decoration: const InputDecoration(
              labelText: 'GitHub Profile',
              hintText: 'https://github.com/yourusername',
              prefixIcon: Icon(Icons.code_rounded),
            ),
          ),
          const SizedBox(height: 16),
          
          // Portfolio
          TextFormField(
            controller: _portfolioController,
            decoration: const InputDecoration(
              labelText: 'Portfolio Website',
              hintText: 'https://yourportfolio.com',
              prefixIcon: Icon(Icons.web_rounded),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skills & Interests',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your technical skills and interests',
            style: GoogleFonts.outfit(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          
          // Skills Section
          Text(
            'Technical Skills',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _skillController,
                  decoration: const InputDecoration(
                    labelText: 'Add Skill',
                    hintText: 'e.g., Flutter, Python, React',
                    prefixIcon: Icon(Icons.code_rounded),
                  ),
                  onFieldSubmitted: (_) => _addSkill(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _addSkill,
                icon: const Icon(Icons.add_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Skills Chips
          if (_skills.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills.map((skill) {
                return Chip(
                  label: Text(skill),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () {
                    setState(() => _skills.remove(skill));
                  },
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                );
              }).toList(),
            ),
          
          const SizedBox(height: 32),
          
          // Interests Section
          Text(
            'Interests',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _interestController,
                  decoration: const InputDecoration(
                    labelText: 'Add Interest',
                    hintText: 'e.g., Machine Learning, Web Development',
                    prefixIcon: Icon(Icons.favorite_outline_rounded),
                  ),
                  onFieldSubmitted: (_) => _addInterest(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _addInterest,
                icon: const Icon(Icons.add_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Interests Chips
          if (_interests.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _interests.map((interest) {
                return Chip(
                  label: Text(interest),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () {
                    setState(() => _interests.remove(interest));
                  },
                  backgroundColor: Colors.green.withValues(alpha: 0.1),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildAcademicStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Academic History',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your previous educational qualifications',
            style: GoogleFonts.outfit(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          
          // Add Academic Record Form
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Academic Record',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _institutionController,
                  decoration: const InputDecoration(
                    labelText: 'Institution Name',
                    hintText: 'e.g., ABC High School',
                  ),
                ),
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _degreeController,
                        decoration: const InputDecoration(
                          labelText: 'Degree/Certificate',
                          hintText: 'e.g., 12th Grade',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _fieldController,
                        decoration: const InputDecoration(
                          labelText: 'Field of Study',
                          hintText: 'e.g., Science',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _gradeController,
                        decoration: const InputDecoration(
                          labelText: 'Grade/Percentage',
                          hintText: 'e.g., 85%',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _startYearController,
                        decoration: const InputDecoration(
                          labelText: 'Start Year',
                          hintText: '2018',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _endYearController,
                        decoration: const InputDecoration(
                          labelText: 'End Year',
                          hintText: '2020',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _addAcademicRecord,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Record'),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Academic Records List
          if (_academicHistory.isNotEmpty) ...[
            Text(
              'Academic Records',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            
            ..._academicHistory.asMap().entries.map((entry) {
              final index = entry.key;
              final record = entry.value;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record['degree'],
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${record['institution']} • ${record['field']}',
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            '${record['start_year']} - ${record['end_year']} • ${record['grade']}',
                            style: GoogleFonts.outfit(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() => _academicHistory.removeAt(index));
                      },
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildProjectsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Projects & Achievements',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Showcase your projects and achievements',
            style: GoogleFonts.outfit(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          
          // Projects Section
          Text(
            'Projects',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              children: [
                TextFormField(
                  controller: _projectTitleController,
                  decoration: const InputDecoration(
                    labelText: 'Project Title',
                    hintText: 'e.g., E-commerce Mobile App',
                  ),
                ),
                const SizedBox(height: 12),
                
                TextFormField(
                  controller: _projectDescController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Brief description of your project...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                
                TextFormField(
                  controller: _projectTechController,
                  decoration: const InputDecoration(
                    labelText: 'Technologies Used',
                    hintText: 'e.g., Flutter, Firebase, Node.js',
                  ),
                ),
                const SizedBox(height: 12),
                
                TextFormField(
                  controller: _projectLinkController,
                  decoration: const InputDecoration(
                    labelText: 'Project Link (Optional)',
                    hintText: 'https://github.com/yourproject',
                  ),
                ),
                const SizedBox(height: 16),
                
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _addProject,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Project'),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Projects List
          if (_projects.isNotEmpty)
            ..._projects.asMap().entries.map((entry) {
              final index = entry.key;
              final project = entry.value;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project['title'],
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            project['description'],
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          if (project['technologies'].isNotEmpty)
                            Text(
                              'Tech: ${project['technologies']}',
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() => _projects.removeAt(index));
                      },
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                  ],
                ),
              );
            }).toList(),
          
          const SizedBox(height: 32),
          
          // Achievements Section
          Text(
            'Achievements',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              children: [
                TextFormField(
                  controller: _achievementTitleController,
                  decoration: const InputDecoration(
                    labelText: 'Achievement Title',
                    hintText: 'e.g., First Prize in Hackathon',
                  ),
                ),
                const SizedBox(height: 12),
                
                TextFormField(
                  controller: _achievementDescController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Brief description of your achievement...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                
                TextFormField(
                  controller: _achievementDateController,
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    hintText: 'e.g., March 2024',
                  ),
                ),
                const SizedBox(height: 16),
                
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _addAchievement,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Achievement'),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Achievements List
          if (_achievements.isNotEmpty)
            ..._achievements.asMap().entries.map((entry) {
              final index = entry.key;
              final achievement = entry.value;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            achievement['title'],
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            achievement['description'],
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          if (achievement['date'].isNotEmpty)
                            Text(
                              achievement['date'],
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() => _achievements.removeAt(index));
                      },
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _currentStep > 0 
            ? IconButton(
                onPressed: _prevStep,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
        title: Text(
          'Complete Your Profile',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            color: AppTheme.textColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Skip profile setup - go through AppWrapper for proper routing
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/dashboard',
                (route) => false,
              );
            },
            child: const Text('Skip for now'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress Indicator
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: List.generate(5, (index) {
                final isActive = index <= _currentStep;
                final isCompleted = index < _currentStep;
                
                return Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isCompleted 
                              ? Colors.green 
                              : isActive 
                                  ? AppTheme.primaryColor 
                                  : Colors.grey[300],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isCompleted 
                              ? Icons.check_rounded 
                              : Icons.circle,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                      if (index < 4)
                        Expanded(
                          child: Container(
                            height: 2,
                            color: index < _currentStep 
                                ? AppTheme.primaryColor 
                                : Colors.grey[300],
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),
          
          // Content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildPhotoStep(),
                _buildPersonalDetailsStep(),
                _buildSkillsStep(),
                _buildAcademicStep(),
                _buildProjectsStep(),
              ],
            ),
          ),
          
          // Navigation Buttons
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _prevStep,
                      child: const Text('Back'),
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: _isLoading ? null : _nextStep,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_currentStep == 4 ? 'Complete Profile' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}