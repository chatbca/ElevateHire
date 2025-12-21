import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_theme.dart';
import 'auth_controller.dart';

class StudentRegistrationScreen extends ConsumerStatefulWidget {
  const StudentRegistrationScreen({super.key});

  @override
  ConsumerState<StudentRegistrationScreen> createState() => _StudentRegistrationScreenState();
}

class _StudentRegistrationScreenState extends ConsumerState<StudentRegistrationScreen> {
  final _pageController = PageController();
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Step 1: Basic Info
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Step 2: College Selection
  String? _selectedCollegeId;
  String? _detectedCollege;
  List<Map<String, dynamic>> _availableColleges = [];
  bool _isLoadingColleges = true;
  
  // Step 3: Academic Details
  final _usnController = TextEditingController();
  String? _selectedDepartment;
  String? _selectedProgram;
  String? _selectedBatch;
  final _currentSemesterController = TextEditingController();
  final _cgpaController = TextEditingController();
  
  List<Map<String, dynamic>> _departments = [];
  List<Map<String, dynamic>> _programs = [];
  List<Map<String, dynamic>> _batches = [];
  
  bool _isLoading = false;
  bool _isLoadingDepartments = false;
  bool _isLoadingPrograms = false;
  bool _isLoadingBatches = false;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _loadColleges();
    _emailController.addListener(_onEmailChanged);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _usnController.dispose();
    _currentSemesterController.dispose();
    _cgpaController.dispose();
    super.dispose();
  }

  Future<void> _loadColleges() async {
    setState(() => _isLoadingColleges = true);
    
    try {
      print('Loading colleges...');
      
      // First, let's check if the organizations table exists and what data it has
      final allOrgsResponse = await Supabase.instance.client
          .from('organizations')
          .select('*')
          .limit(5);
      
      print('Sample organizations data: $allOrgsResponse');
      
      // Now get all organizations and filter for colleges
      final response = await Supabase.instance.client
          .from('organizations')
          .select('id, name, allowed_emails_domain, type')
          .order('name');
      
      print('All organizations: $response');
      
      // Filter for colleges (include all educational institution types)
      final colleges = response.where((org) => 
        org['type'] == 'college' || 
        org['type'] == 'university' || 
        org['type'] == 'institute' ||
        org['type'] == 'Affiliated' ||  // Include the actual type from database
        org['type'] == null  // Include null types (default to college)
      ).toList();
      
      print('Filtered colleges: $colleges');
      
      // If no colleges found, create a sample one for testing
      if (colleges.isEmpty) {
        print('No colleges found, creating sample college...');
        await _createSampleCollege();
        // Reload after creating sample
        return _loadColleges();
      }
      
      setState(() {
        _availableColleges = List<Map<String, dynamic>>.from(colleges);
        _isLoadingColleges = false;
      });
      
      print('Available colleges set: $_availableColleges');
    } catch (e) {
      print('Error loading colleges: $e');
      setState(() => _isLoadingColleges = false);
      
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading colleges: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _createSampleCollege() async {
    try {
      await Supabase.instance.client.from('organizations').insert({
        'name': 'PES Institute of Management (Sample)',
        'type': 'college',
        'allowed_emails_domain': 'pim.ac.in',
        'website': 'https://pim.ac.in',
        'description': 'Sample college for testing student registration',
      });
      print('Sample college created successfully');
    } catch (e) {
      print('Error creating sample college: $e');
    }
  }

  void _onEmailChanged() {
    final email = _emailController.text.trim();
    if (email.contains('@')) {
      final domain = email.split('@').last.toLowerCase();
      
      // Find matching college by domain
      final matchingCollege = _availableColleges.firstWhere(
        (college) => college['allowed_emails_domain'] == domain,
        orElse: () => {},
      );
      
      if (matchingCollege.isNotEmpty) {
        setState(() {
          _detectedCollege = matchingCollege['name'];
          _selectedCollegeId = matchingCollege['id'];
        });
        _loadDepartments(matchingCollege['id']);
      } else {
        setState(() {
          _detectedCollege = null;
          _selectedCollegeId = null;
        });
      }
    }
  }

  Future<void> _loadDepartments(String collegeId) async {
    setState(() => _isLoadingDepartments = true);
    
    try {
      print('Loading departments for college: $collegeId');
      final response = await Supabase.instance.client
          .from('college_departments')
          .select('id, name')
          .eq('org_id', collegeId)
          .order('name');
      
      print('Departments response: $response');
      
      setState(() {
        _departments = List<Map<String, dynamic>>.from(response);
        _selectedDepartment = null;
        _programs = [];
        _batches = [];
        _isLoadingDepartments = false;
      });
      
      print('Departments loaded: $_departments');
    } catch (e) {
      print('Error loading departments: $e');
      setState(() => _isLoadingDepartments = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading departments: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadPrograms(String departmentId) async {
    setState(() => _isLoadingPrograms = true);
    
    try {
      print('Loading programs for department: $departmentId');
      final response = await Supabase.instance.client
          .from('college_programs')
          .select('id, name, duration_years')
          .eq('dept_id', departmentId)
          .order('name');
      
      print('Programs response: $response');
      
      setState(() {
        _programs = List<Map<String, dynamic>>.from(response);
        _selectedProgram = null;
        _batches = [];
        _isLoadingPrograms = false;
      });
      
      print('Programs loaded: $_programs');
    } catch (e) {
      print('Error loading programs: $e');
      setState(() => _isLoadingPrograms = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading programs: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadBatches(String programId) async {
    setState(() => _isLoadingBatches = true);
    
    try {
      print('Loading batches for program: $programId');
      final response = await Supabase.instance.client
          .from('college_batches')
          .select('id, name, start_year, end_year')
          .eq('program_id', programId)
          .order('start_year', ascending: false);
      
      print('Batches response: $response');
      
      setState(() {
        _batches = List<Map<String, dynamic>>.from(response);
        _selectedBatch = null;
        _isLoadingBatches = false;
      });
      
      print('Batches loaded: $_batches');
    } catch (e) {
      print('Error loading batches: $e');
      setState(() => _isLoadingBatches = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading batches: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _nextStep() {
    if (_currentStep < 2) {
      if (_validateCurrentStep()) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
        setState(() => _currentStep++);
      }
    } else {
      _register();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _formKey.currentState?.validate() ?? false;
      case 1:
        return _selectedCollegeId != null;
      case 2:
        // Allow proceeding even if some academic data is missing due to database constraints
        return _usnController.text.isNotEmpty;
      default:
        return true;
    }
  }

  Future<void> _register() async {
    if (!_validateCurrentStep()) return;
    
    setState(() => _isLoading = true);
    
    try {
      await ref.read(authControllerProvider.notifier).signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        role: 'student',
        additionalData: {
          'full_name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'college_id': _selectedCollegeId,
          'department_id': _selectedDepartment, // Can be null
          'program_id': _selectedProgram, // Can be null
          'batch_id': _selectedBatch, // Can be null
          'usn': _usnController.text.trim(),
          'current_semester': int.tryParse(_currentSemesterController.text) ?? 1,
          'cgpa': double.tryParse(_cgpaController.text) ?? 0.0,
        },
      );
      
      if (mounted) {
        // Navigate to profile completion screen
        Navigator.pushReplacementNamed(context, '/student-profile-setup');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration failed: $e'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: _prevStep,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          'Student Registration',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            color: AppTheme.textColor,
          ),
        ),
      ),
      body: Column(
        children: [
          // Progress Indicator
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: List.generate(3, (index) {
                final isActive = index <= _currentStep;
                final isCompleted = index < _currentStep;
                
                return Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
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
                          size: 16,
                        ),
                      ),
                      if (index < 2)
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
          
          // Step Labels
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Basic Info', style: GoogleFonts.outfit(fontSize: 12)),
                Text('College', style: GoogleFonts.outfit(fontSize: 12)),
                Text('Academic', style: GoogleFonts.outfit(fontSize: 12)),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildBasicInfoStep(),
                _buildCollegeSelectionStep(),
                _buildAcademicDetailsStep(),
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
                        : Text(_currentStep == 2 ? 'Register' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildBasicInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Basic Information',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Let\'s start with your basic details',
              style: GoogleFonts.outfit(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            
            // Full Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                hintText: 'Enter your full name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Please enter your full name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Email
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email Address',
                hintText: 'Enter your college email',
                prefixIcon: const Icon(Icons.email_outlined),
                suffixIcon: _detectedCollege != null
                    ? Icon(Icons.check_circle, color: Colors.green[600])
                    : null,
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Please enter your email';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            if (_detectedCollege != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.school_rounded, color: Colors.green[600], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'College detected: $_detectedCollege',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            color: Colors.green[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            
            // Phone
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: 'Enter your phone number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Please enter your phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Password
            TextFormField(
              controller: _passwordController,
              obscureText: !_isPasswordVisible,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Create a strong password',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                  icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility),
                ),
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Please enter a password';
                }
                if (value!.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Confirm Password
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: !_isPasswordVisible,
              decoration: const InputDecoration(
                labelText: 'Confirm Password',
                hintText: 'Re-enter your password',
                prefixIcon: Icon(Icons.lock_outline_rounded),
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Please confirm your password';
                }
                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollegeSelectionStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'College Selection',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _detectedCollege != null 
                ? 'We\'ve automatically detected your college'
                : 'Select your college from the list below',
            style: GoogleFonts.outfit(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          
          if (_detectedCollege != null) ...[
            // Auto-detected college
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green[300]!),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[600],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.school_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _detectedCollege!,
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textColor,
                          ),
                        ),
                        Text(
                          'Auto-detected from your email domain',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.check_circle, color: Colors.green[600], size: 28),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Or choose a different college:',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppTheme.textColor,
              ),
            ),
            const SizedBox(height: 16),
          ],
          
          // College list
          if (_isLoadingColleges)
            const Center(
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading colleges...'),
                ],
              ),
            )
          else if (_availableColleges.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(Icons.warning_rounded, size: 48, color: Colors.orange),
                  SizedBox(height: 16),
                  Text(
                    'No colleges found',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please contact support to add your college',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: _loadColleges,
                        child: Text('Retry'),
                      ),
                      SizedBox(width: 12),
                      FilledButton(
                        onPressed: () async {
                          await _createSampleCollege();
                          _loadColleges();
                        },
                        child: Text('Add Sample College'),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            ...(_availableColleges.map((college) {
              final isSelected = _selectedCollegeId == college['id'];
              final isDetected = _detectedCollege == college['name'];
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedCollegeId = college['id'];
                    });
                    _loadDepartments(college['id']);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primaryColor.withValues(alpha: 0.1) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected 
                            ? AppTheme.primaryColor 
                            : isDetected 
                                ? Colors.green[300]! 
                                : Colors.grey[300]!,
                        width: isSelected || isDetected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? AppTheme.primaryColor 
                                : isDetected 
                                    ? Colors.green[600] 
                                    : Colors.grey[400],
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                college['name'],
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textColor,
                                ),
                              ),
                              if (college['allowed_emails_domain'] != null)
                                Text(
                                  '@${college['allowed_emails_domain']}',
                                  style: GoogleFonts.outfit(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle, color: AppTheme.primaryColor),
                        if (isDetected && !isSelected)
                          Icon(Icons.auto_awesome, color: Colors.green[600]),
                      ],
                    ),
                  ),
                ),
              );
            }).toList()),
        ],
      ),
    );
  }

  Widget _buildAcademicDetailsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Academic Details',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tell us about your academic background',
            style: GoogleFonts.outfit(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          
          // USN
          TextFormField(
            controller: _usnController,
            decoration: const InputDecoration(
              labelText: 'USN / Roll Number',
              hintText: 'Enter your university seat number',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            validator: (value) {
              if (value?.isEmpty ?? true) {
                return 'Please enter your USN';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Department Dropdown
          DropdownButtonFormField<String>(
            value: _selectedDepartment,
            decoration: InputDecoration(
              labelText: 'Department',
              prefixIcon: const Icon(Icons.business_outlined),
              suffixIcon: _isLoadingDepartments 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              helperText: _departments.isEmpty && !_isLoadingDepartments 
                  ? 'No departments available for this college'
                  : null,
            ),
            items: _isLoadingDepartments 
                ? [] 
                : _departments.isEmpty
                    ? [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('No departments available'),
                        )
                      ]
                    : _departments.map<DropdownMenuItem<String>>((dept) {
                        return DropdownMenuItem<String>(
                          value: dept['id'],
                          child: Text(dept['name']),
                        );
                      }).toList(),
            onChanged: _isLoadingDepartments || _departments.isEmpty
                ? null 
                : (value) {
                    setState(() {
                      _selectedDepartment = value;
                      _selectedProgram = null;
                      _selectedBatch = null;
                    });
                    if (value != null) {
                      _loadPrograms(value);
                    }
                  },
            validator: (value) {
              if (_departments.isEmpty) {
                return 'No departments available for this college';
              }
              if (value == null) {
                return 'Please select your department';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Program Dropdown
          DropdownButtonFormField<String>(
            value: _selectedProgram,
            decoration: InputDecoration(
              labelText: 'Program',
              prefixIcon: const Icon(Icons.school_outlined),
              suffixIcon: _isLoadingPrograms 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              helperText: _programs.isEmpty && !_isLoadingPrograms && _selectedDepartment != null
                  ? 'No programs available for this department'
                  : null,
            ),
            items: _isLoadingPrograms 
                ? [] 
                : _programs.isEmpty
                    ? [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('No programs available'),
                        )
                      ]
                    : _programs.map<DropdownMenuItem<String>>((program) {
                        return DropdownMenuItem<String>(
                          value: program['id'],
                          child: Text('${program['name']} (${program['duration_years']} years)'),
                        );
                      }).toList(),
            onChanged: _isLoadingPrograms || _programs.isEmpty
                ? null 
                : (value) {
                    setState(() {
                      _selectedProgram = value;
                      _selectedBatch = null;
                    });
                    if (value != null) {
                      _loadBatches(value);
                    }
                  },
            validator: (value) {
              if (_selectedDepartment != null && _programs.isEmpty) {
                return 'No programs available for this department';
              }
              if (value == null) {
                return 'Please select your program';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Batch Dropdown
          DropdownButtonFormField<String>(
            value: _selectedBatch,
            decoration: InputDecoration(
              labelText: 'Batch',
              prefixIcon: const Icon(Icons.group_outlined),
              suffixIcon: _isLoadingBatches 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              helperText: _batches.isEmpty && !_isLoadingBatches && _selectedProgram != null
                  ? 'No batches available for this program'
                  : null,
            ),
            items: _isLoadingBatches 
                ? [] 
                : _batches.isEmpty
                    ? [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('No batches available'),
                        )
                      ]
                    : _batches.map<DropdownMenuItem<String>>((batch) {
                        return DropdownMenuItem<String>(
                          value: batch['id'],
                          child: Text('${batch['name']} (${batch['start_year']}-${batch['end_year']})'),
                        );
                      }).toList(),
            onChanged: _isLoadingBatches || _batches.isEmpty
                ? null 
                : (value) {
                    setState(() => _selectedBatch = value);
                  },
            validator: (value) {
              if (_selectedProgram != null && _batches.isEmpty) {
                return 'No batches available for this program';
              }
              if (value == null) {
                return 'Please select your batch';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Current Semester
          TextFormField(
            controller: _currentSemesterController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Current Semester',
              hintText: 'e.g., 6',
              prefixIcon: Icon(Icons.calendar_today_outlined),
            ),
            validator: (value) {
              if (value?.isEmpty ?? true) {
                return 'Please enter your current semester';
              }
              final semester = int.tryParse(value!);
              if (semester == null || semester < 1 || semester > 10) {
                return 'Please enter a valid semester (1-10)';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // CGPA
          TextFormField(
            controller: _cgpaController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Current CGPA',
              hintText: 'e.g., 8.5',
              prefixIcon: Icon(Icons.grade_outlined),
            ),
            validator: (value) {
              if (value?.isEmpty ?? true) {
                return 'Please enter your CGPA';
              }
              final cgpa = double.tryParse(value!);
              if (cgpa == null || cgpa < 0 || cgpa > 10) {
                return 'Please enter a valid CGPA (0-10)';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}