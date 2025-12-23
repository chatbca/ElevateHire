import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_theme.dart';

class StudentProfileScreen extends ConsumerStatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  ConsumerState<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends ConsumerState<StudentProfileScreen> {
  Map<String, dynamic>? _studentProfile;
  Map<String, dynamic>? _collegeInfo;
  bool _isLoading = true;
  bool _isEditing = false;

  // Controllers for editable fields
  final _bioController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _githubController = TextEditingController();
  final _portfolioController = TextEditingController();
  final _skillController = TextEditingController();
  final List<String> _skills = [];
  final List<String> _interests = [];
  final _interestController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadStudentProfile();
  }

  @override
  void dispose() {
    _bioController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    _portfolioController.dispose();
    _skillController.dispose();
    _interestController.dispose();
    super.dispose();
  }

  Future<void> _loadStudentProfile() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      // Load student profile with college information
      final response = await Supabase.instance.client
          .from('profiles')
          .select('''
            *,
            organizations!inner(
              id, name, type, logo_url, website, 
              allowed_emails_domain, primary_color, tagline,
              address_city, address_state, address_country
            ),
            college_departments(id, name),
            college_programs(id, name, duration_years),
            college_batches(id, name, start_year, end_year)
          ''')
          .eq('id', user.id)
          .single();

      setState(() {
        _studentProfile = response;
        _collegeInfo = response['organizations'];
        _isLoading = false;
        
        // Populate controllers
        _bioController.text = response['bio'] ?? '';
        _phoneController.text = response['phone'] ?? '';
        _addressController.text = response['address'] ?? '';
        _linkedinController.text = response['linkedin_url'] ?? '';
        _githubController.text = response['github_url'] ?? '';
        _portfolioController.text = response['portfolio_url'] ?? '';
        
        // Populate skills and interests
        if (response['skills'] != null) {
          _skills.clear();
          _skills.addAll(List<String>.from(response['skills']));
        }
        if (response['interests'] != null) {
          _interests.clear();
          _interests.addAll(List<String>.from(response['interests']));
        }
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      await Supabase.instance.client.from('profiles').update({
        'bio': _bioController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'linkedin_url': _linkedinController.text.trim(),
        'github_url': _githubController.text.trim(),
        'portfolio_url': _portfolioController.text.trim(),
        'skills': _skills,
        'interests': _interests,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', user.id);

      setState(() => _isEditing = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
      
      await _loadStudentProfile(); // Refresh data
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_studentProfile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(
          child: Text('Error loading profile'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          'My Profile',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              onPressed: () => setState(() => _isEditing = true),
              icon: const Icon(Icons.edit_rounded),
            )
          else ...[
            IconButton(
              onPressed: () => setState(() => _isEditing = false),
              icon: const Icon(Icons.close_rounded),
            ),
            IconButton(
              onPressed: _saveProfile,
              icon: const Icon(Icons.check_rounded),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header with College Verification
            _buildProfileHeader(),
            const SizedBox(height: 24),
            
            // College Information Card
            _buildCollegeCard(),
            const SizedBox(height: 24),
            
            // Personal Information
            _buildPersonalInfoCard(),
            const SizedBox(height: 24),
            
            // Academic Information
            _buildAcademicInfoCard(),
            const SizedBox(height: 24),
            
            // Skills & Interests
            _buildSkillsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Profile Image
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                backgroundImage: _studentProfile!['profile_image_url'] != null
                    ? NetworkImage(_studentProfile!['profile_image_url'])
                    : null,
                child: _studentProfile!['profile_image_url'] == null
                    ? Icon(
                        Icons.person_rounded,
                        size: 50,
                        color: Colors.white.withValues(alpha: 0.8),
                      )
                    : null,
              ),
              // College Verification Badge
              if (_collegeInfo != null)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Name
          Text(
            _studentProfile!['full_name'] ?? 'Student',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          
          // USN
          if (_studentProfile!['usn'] != null)
            Text(
              _studentProfile!['usn'],
              style: GoogleFonts.outfit(
                fontSize: 16,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          
          // Profile Completion
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Profile ${_studentProfile!['profile_completion'] ?? 30}% Complete',
              style: GoogleFonts.outfit(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollegeCard() {
    if (_collegeInfo == null) return const SizedBox.shrink();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // College Logo
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: _collegeInfo!['logo_url'] != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          _collegeInfo!['logo_url'],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.school_rounded,
                              color: Colors.grey[600],
                              size: 30,
                            );
                          },
                        ),
                      )
                    : Icon(
                        Icons.school_rounded,
                        color: Colors.grey[600],
                        size: 30,
                      ),
              ),
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _collegeInfo!['name'] ?? 'College',
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textColor,
                            ),
                          ),
                        ),
                        // Verified Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                color: Colors.green,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Verified',
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  color: Colors.green[700],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_collegeInfo!['tagline'] != null)
                      Text(
                        _collegeInfo!['tagline'],
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    if (_collegeInfo!['address_city'] != null)
                      Text(
                        '${_collegeInfo!['address_city']}, ${_collegeInfo!['address_state'] ?? ''}',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Information',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          
          // Bio
          if (_isEditing)
            TextFormField(
              controller: _bioController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Bio',
                hintText: 'Tell us about yourself...',
                border: OutlineInputBorder(),
              ),
            )
          else if (_studentProfile!['bio'] != null && _studentProfile!['bio'].isNotEmpty)
            _buildInfoRow('Bio', _studentProfile!['bio']),
          
          const SizedBox(height: 12),
          
          // Phone
          if (_isEditing)
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            )
          else
            _buildInfoRow('Phone', _studentProfile!['phone'] ?? 'Not provided'),
          
          const SizedBox(height: 12),
          
          // Email (read-only)
          _buildInfoRow('Email', _studentProfile!['email'] ?? 'Not available'),
          
          const SizedBox(height: 12),
          
          // Address
          if (_isEditing)
            TextFormField(
              controller: _addressController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Address',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            )
          else if (_studentProfile!['address'] != null && _studentProfile!['address'].isNotEmpty)
            _buildInfoRow('Address', _studentProfile!['address']),
        ],
      ),
    );
  }

  Widget _buildAcademicInfoCard() {
    final department = _studentProfile!['college_departments'];
    final program = _studentProfile!['college_programs'];
    final batch = _studentProfile!['college_batches'];
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Academic Information',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildInfoRow('USN', _studentProfile!['usn'] ?? 'Not provided'),
          _buildInfoRow('Department', department?['name'] ?? 'Not specified'),
          _buildInfoRow('Program', program != null 
              ? '${program['name']} (${program['duration_years']} years)' 
              : 'Not specified'),
          _buildInfoRow('Batch', batch != null 
              ? '${batch['name']} (${batch['start_year']}-${batch['end_year']})' 
              : 'Not specified'),
          _buildInfoRow('Current Semester', '${_studentProfile!['current_semester'] ?? 'N/A'}'),
          _buildInfoRow('CGPA', '${_studentProfile!['cgpa'] ?? 'N/A'}', isLast: true),
        ],
      ),
    );
  }

  Widget _buildSkillsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skills & Interests',
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),
          
          // Skills Section
          Text(
            'Technical Skills',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          
          if (_isEditing) ...[
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _skillController,
                    decoration: const InputDecoration(
                      hintText: 'Add a skill',
                      border: OutlineInputBorder(),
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
            const SizedBox(height: 8),
          ],
          
          if (_skills.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills.map((skill) {
                return Chip(
                  label: Text(skill),
                  deleteIcon: _isEditing ? const Icon(Icons.close, size: 18) : null,
                  onDeleted: _isEditing ? () {
                    setState(() => _skills.remove(skill));
                  } : null,
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                );
              }).toList(),
            )
          else
            Text(
              'No skills added yet',
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          
          const SizedBox(height: 24),
          
          // Interests Section
          Text(
            'Interests',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          
          if (_isEditing) ...[
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _interestController,
                    decoration: const InputDecoration(
                      hintText: 'Add an interest',
                      border: OutlineInputBorder(),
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
            const SizedBox(height: 8),
          ],
          
          if (_interests.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _interests.map((interest) {
                return Chip(
                  label: Text(interest),
                  deleteIcon: _isEditing ? const Icon(Icons.close, size: 18) : null,
                  onDeleted: _isEditing ? () {
                    setState(() => _interests.remove(interest));
                  } : null,
                  backgroundColor: Colors.green.withValues(alpha: 0.1),
                );
              }).toList(),
            )
          else
            Text(
              'No interests added yet',
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              child: Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: AppTheme.textColor,
                ),
              ),
            ),
          ],
        ),
        if (!isLast) ...[
          const SizedBox(height: 12),
          Divider(color: Colors.grey[200]),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}