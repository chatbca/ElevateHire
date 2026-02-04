import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../jobs/data/hiring_pipeline_repository.dart';

class JobPostingScreen extends ConsumerStatefulWidget {
  const JobPostingScreen({super.key});

  @override
  ConsumerState<JobPostingScreen> createState() => _JobPostingScreenState();
}

class _JobPostingScreenState extends ConsumerState<JobPostingScreen> {
  final _formKey = GlobalKey<FormState>();

  // Basic Info
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryController = TextEditingController();
  String _jobType = 'Full-time';

  // Video Interview Config
  bool _enableVideoInterview = false;
  final List<TextEditingController> _questionControllers = [];

  // Hiring Rounds Configuration
  List<Map<String, dynamic>> _hiringRounds = [
    {
      'round_type': 'resume_screening',
      'title': 'Resume Screening',
      'submission_type': 'none',
      'instructions': 'Initial resume and profile review',
      'is_mandatory': true,
    },
  ];

  final List<Map<String, dynamic>> _availableRoundTypes = [
    {
      'type': 'resume_screening',
      'label': 'Resume Screening',
      'icon': Icons.description,
    },
    {
      'type': 'video_introduction',
      'label': 'Video Introduction',
      'icon': Icons.videocam,
    },
    {'type': 'technical', 'label': 'Technical Round', 'icon': Icons.code},
    {'type': 'hr', 'label': 'HR Interview', 'icon': Icons.people},
    {'type': 'coding', 'label': 'Coding Challenge', 'icon': Icons.terminal},
    {'type': 'quiz', 'label': 'Quiz/MCQ', 'icon': Icons.quiz},
    {
      'type': 'final_selection',
      'label': 'Final Selection',
      'icon': Icons.check_circle,
    },
    {'type': 'custom', 'label': 'Custom Round', 'icon': Icons.extension},
  ];

  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _requirementsController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    for (var c in _questionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addQuestion() {
    setState(() {
      _questionControllers.add(TextEditingController());
    });
  }

  void _removeQuestion(int index) {
    setState(() {
      final controller = _questionControllers[index];
      _questionControllers.removeAt(index);
      controller.dispose();
    });
  }

  Future<void> _postJob() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      // Get recruiter's organization (optional logic, defaults to null if not found)
      final profile = await Supabase.instance.client
          .from('profiles')
          .select('organization_id')
          .eq('id', user.id)
          .single();

      final orgId = profile['organization_id'];

      // Prepare screening questions
      List<String> questions = [];
      if (_enableVideoInterview) {
        questions = _questionControllers
            .map((c) => c.text.trim())
            .where((t) => t.isNotEmpty)
            .toList();
      }

      final jobData = {
        'posted_by': user.id,
        'organization_id': orgId,
        'recruiter_id': user.id,
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'requirements': _requirementsController.text.trim(),
        'location': _locationController.text.trim(),
        'salary_range': _salaryController.text.trim(),
        'job_type': _jobType,
        'status': 'open',
        'screening_questions': questions,
        'created_at': DateTime.now().toIso8601String(),
      };

      // Insert job and get the ID
      final jobResponse = await Supabase.instance.client
          .from('jobs')
          .insert(jobData)
          .select('id')
          .single();

      final jobId = jobResponse['id'];

      // Insert hiring rounds
      if (_hiringRounds.isNotEmpty && jobId != null) {
        for (int i = 0; i < _hiringRounds.length; i++) {
          final round = _hiringRounds[i];
          await Supabase.instance.client.from('job_rounds').insert({
            'job_id': jobId,
            'round_number': i + 1,
            'round_type': round['round_type'],
            'title': round['title'],
            'instructions': round['instructions'] ?? '',
            'submission_type': round['submission_type'],
            'is_mandatory': round['is_mandatory'] ?? true,
          });
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job posted with hiring rounds!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error posting job: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Post New Job',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildSectionHeader('Basic Details'),
            _buildTextField(
              'Job Title',
              _titleController,
              'e.g. Senior Flutter Developer',
            ),
            const SizedBox(height: 16),
            _buildTextField(
              'Location',
              _locationController,
              'e.g. Remote, Bangalore',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    'Salary Range',
                    _salaryController,
                    'e.g. â‚¹10L - â‚¹15L',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Job Type',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _jobType,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items:
                            ['Full-time', 'Part-time', 'Internship', 'Contract']
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t, style: GoogleFonts.outfit()),
                                  ),
                                )
                                .toList(),
                        onChanged: (v) => setState(() => _jobType = v!),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
            _buildSectionHeader('Description & Requirements'),
            _buildTextField(
              'Job Description',
              _descriptionController,
              'Describe the role and responsibilities...',
              maxLines: 5,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              'Conditions / Requirements',
              _requirementsController,
              '- Must have 3+ years experience\n- Bachelor\'s degree or equivalent...',
              maxLines: 5,
            ),

            const SizedBox(height: 32),
            _buildSectionHeader('Video Screening', icon: Icons.videocam),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Enable Video Interview',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Candidates must answer recorded questions',
                      style: GoogleFonts.outfit(color: Colors.grey[600]),
                    ),
                    value: _enableVideoInterview,
                    onChanged: (val) => setState(() {
                      _enableVideoInterview = val;
                      if (val && _questionControllers.isEmpty) _addQuestion();
                    }),
                  ),

                  if (_enableVideoInterview) ...[
                    const Divider(),
                    const SizedBox(height: 8),
                    ...List.generate(_questionControllers.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                'Question ${index + 1}',
                                _questionControllers[index],
                                'e.g. Tell us about a challenging project...',
                                isDense: true,
                              ),
                            ),
                            if (_questionControllers.length > 1)
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () => _removeQuestion(index),
                              ),
                          ],
                        ),
                      );
                    }),
                    TextButton.icon(
                      onPressed: _addQuestion,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Another Question'),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 32),
            _buildSectionHeader('Hiring Rounds', icon: Icons.timeline),
            _buildHiringRoundsSection(),

            const SizedBox(height: 40),
            FilledButton(
              onPressed: _isLoading ? null : _postJob,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      'Post Job',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: Colors.blue.shade700),
            const SizedBox(width: 8),
          ],
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    bool isDense = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isDense) ...[
          Text(label, style: GoogleFonts.outfit(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: (val) => val == null || val.isEmpty ? 'Required' : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.outfit(color: Colors.grey[400]),
            filled: true,
            fillColor: Colors.white,
            contentPadding: isDense
                ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
                : const EdgeInsets.all(16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHiringRoundsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.purple.shade50.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purple.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Configure the interview rounds for this job',
            style: GoogleFonts.outfit(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),

          // Rounds list
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _hiringRounds.length,
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) newIndex--;
                final item = _hiringRounds.removeAt(oldIndex);
                _hiringRounds.insert(newIndex, item);
              });
            },
            itemBuilder: (context, index) {
              final round = _hiringRounds[index];
              final roundType = _availableRoundTypes.firstWhere(
                (r) => r['type'] == round['round_type'],
                orElse: () => _availableRoundTypes.last,
              );

              return Container(
                key: ValueKey('round_$index'),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        roundType['icon'] as IconData,
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Round ${index + 1}: ${round['title']}',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                roundType['label'] as String,
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _getSubmissionTypeLabel(
                                    round['submission_type'],
                                  ),
                                  style: GoogleFonts.outfit(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () => _editRound(index),
                    ),
                    if (_hiringRounds.length > 1)
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          setState(() => _hiringRounds.removeAt(index));
                        },
                      ),
                    const Icon(Icons.drag_handle, color: Colors.grey),
                  ],
                ),
              );
            },
          ),

          // Add Round Button
          TextButton.icon(
            onPressed: _addRound,
            icon: const Icon(Icons.add),
            label: const Text('Add Interview Round'),
          ),
        ],
      ),
    );
  }

  void _addRound() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Select Round Type',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _availableRoundTypes.length,
                itemBuilder: (context, index) {
                  final type = _availableRoundTypes[index];
                  return ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        type['icon'] as IconData,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    title: Text(
                      type['label'] as String,
                      style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                    ),
                    onTap: () {
                      setState(() {
                        _hiringRounds.add({
                          'round_type': type['type'],
                          'title': type['label'],
                          'submission_type':
                              type['type'] == 'video_introduction'
                              ? 'video'
                              : type['type'] == 'coding'
                              ? 'coding'
                              : type['type'] == 'quiz'
                              ? 'quiz'
                              : 'none',
                          'instructions': '',
                          'is_mandatory': true,
                        });
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getSubmissionTypeLabel(String? type) {
    switch (type) {
      case 'video':
        return 'Video';
      case 'text':
        return 'Text';
      case 'file':
        return 'File';
      case 'coding':
        return 'Coding';
      case 'quiz':
        return 'Quiz';
      case 'none':
      default:
        return 'Meeting/Screening';
    }
  }
}
c l a s s   Q u i z C o n f i g D i a l o g   e x t e n d s   S t a t e f u l W i d g e t   { 
 
     f i n a l   L i s t < M a p < S t r i n g ,   d y n a m i c > >   i n i t i a l Q u e s t i o n s ; 
 
 
 
     c o n s t   Q u i z C o n f i g D i a l o g ( { s u p e r . k e y ,   r e q u i r e d   t h i s . i n i t i a l Q u e s t i o n s } ) ; 
 
 
 
     @ o v e r r i d e 
 
     S t a t e < Q u i z C o n f i g D i a l o g >   c r e a t e S t a t e ( )   = >   _ Q u i z C o n f i g D i a l o g S t a t e ( ) ; 
 
 } 
 
 
 
 c l a s s   _ Q u i z C o n f i g D i a l o g S t a t e   e x t e n d s   S t a t e < Q u i z C o n f i g D i a l o g >   { 
 
     l a t e   L i s t < M a p < S t r i n g ,   d y n a m i c > >   _ q u e s t i o n s ; 
 
 
 
     @ o v e r r i d e 
 
     v o i d   i n i t S t a t e ( )   { 
 
         s u p e r . i n i t S t a t e ( ) ; 
 
         / /   D e e p   c o p y   t o   a v o i d   m u t a t i n g   p a r e n t   s t a t e   d i r e c t l y 
 
         _ q u e s t i o n s   =   w i d g e t . i n i t i a l Q u e s t i o n s 
 
                 . m a p ( ( q )   = >   M a p < S t r i n g ,   d y n a m i c > . f r o m ( q ) ) 
 
                 . t o L i s t ( ) ; 
 
     } 
 
 
 
     v o i d   _ a d d Q u e s t i o n ( )   { 
 
         s e t S t a t e ( ( )   { 
 
             _ q u e s t i o n s . a d d ( { 
 
                 ' q u e s t i o n ' :   ' ' , 
 
                 ' o p t i o n s ' :   [ ' ' ,   ' ' ,   ' ' ,   ' ' ] , 
 
                 ' c o r r e c t _ o p t i o n ' :   0 ,   / /   0 - 3   i n d e x 
 
             } ) ; 
 
         } ) ; 
 
     } 
 
 
 
     v o i d   _ r e m o v e Q u e s t i o n ( i n t   i n d e x )   { 
 
         s e t S t a t e ( ( )   { 
 
             _ q u e s t i o n s . r e m o v e A t ( i n d e x ) ; 
 
         } ) ; 
 
     } 
 
 
 
     @ o v e r r i d e 
 
     W i d g e t   b u i l d ( B u i l d C o n t e x t   c o n t e x t )   { 
 
         r e t u r n   S c a f f o l d ( 
 
             a p p B a r :   A p p B a r ( 
 
                 t i t l e :   T e x t ( 
 
                     ' C o n f i g u r e   Q u i z   ( $ { _ q u e s t i o n s . l e n g t h }   Q u e s t i o n s ) ' , 
 
                     s t y l e :   G o o g l e F o n t s . o u t f i t ( f o n t W e i g h t :   F o n t W e i g h t . b o l d ) , 
 
                 ) , 
 
                 a c t i o n s :   [ 
 
                     T e x t B u t t o n ( 
 
                         o n P r e s s e d :   ( )   = >   N a v i g a t o r . p o p ( c o n t e x t ,   _ q u e s t i o n s ) , 
 
                         c h i l d :   c o n s t   T e x t ( ' S a v e ' ) , 
 
                     ) , 
 
                 ] , 
 
             ) , 
 
             b o d y :   _ q u e s t i o n s . i s E m p t y 
 
                     ?   C e n t e r ( 
 
                             c h i l d :   C o l u m n ( 
 
                                 m a i n A x i s A l i g n m e n t :   M a i n A x i s A l i g n m e n t . c e n t e r , 
 
                                 c h i l d r e n :   [ 
 
                                     c o n s t   I c o n ( I c o n s . q u i z _ o u t l i n e d ,   s i z e :   6 4 ,   c o l o r :   C o l o r s . g r e y ) , 
 
                                     c o n s t   S i z e d B o x ( h e i g h t :   1 6 ) , 
 
                                     T e x t ( 
 
                                         ' N o   q u e s t i o n s   a d d e d   y e t ' , 
 
                                         s t y l e :   G o o g l e F o n t s . o u t f i t ( 
 
                                             f o n t S i z e :   1 6 , 
 
                                             c o l o r :   C o l o r s . g r e y [ 6 0 0 ] , 
 
                                         ) , 
 
                                     ) , 
 
                                     c o n s t   S i z e d B o x ( h e i g h t :   2 4 ) , 
 
                                     F i l l e d B u t t o n . i c o n ( 
 
                                         o n P r e s s e d :   _ a d d Q u e s t i o n , 
 
                                         i c o n :   c o n s t   I c o n ( I c o n s . a d d ) , 
 
                                         l a b e l :   c o n s t   T e x t ( ' A d d   F i r s t   Q u e s t i o n ' ) , 
 
                                     ) , 
 
                                 ] , 
 
                             ) , 
 
                         ) 
 
                     :   L i s t V i e w . b u i l d e r ( 
 
                             p a d d i n g :   c o n s t   E d g e I n s e t s . a l l ( 1 6 ) , 
 
                             i t e m C o u n t :   _ q u e s t i o n s . l e n g t h   +   1 , 
 
                             i t e m B u i l d e r :   ( c o n t e x t ,   i n d e x )   { 
 
                                 i f   ( i n d e x   = =   _ q u e s t i o n s . l e n g t h )   { 
 
                                     r e t u r n   P a d d i n g ( 
 
                                         p a d d i n g :   c o n s t   E d g e I n s e t s . o n l y ( t o p :   1 6 ,   b o t t o m :   3 2 ) , 
 
                                         c h i l d :   O u t l i n e d B u t t o n . i c o n ( 
 
                                             o n P r e s s e d :   _ a d d Q u e s t i o n , 
 
                                             i c o n :   c o n s t   I c o n ( I c o n s . a d d ) , 
 
                                             l a b e l :   c o n s t   T e x t ( ' A d d   A n o t h e r   Q u e s t i o n ' ) , 
 
                                             s t y l e :   O u t l i n e d B u t t o n . s t y l e F r o m ( 
 
                                                 p a d d i n g :   c o n s t   E d g e I n s e t s . a l l ( 1 6 ) , 
 
                                             ) , 
 
                                         ) , 
 
                                     ) ; 
 
                                 } 
 
 
 
                                 f i n a l   q u e s t i o n   =   _ q u e s t i o n s [ i n d e x ] ; 
 
                                 r e t u r n   C a r d ( 
 
                                     m a r g i n :   c o n s t   E d g e I n s e t s . o n l y ( b o t t o m :   1 6 ) , 
 
                                     s h a p e :   R o u n d e d R e c t a n g l e B o r d e r ( 
 
                                         b o r d e r R a d i u s :   B o r d e r R a d i u s . c i r c u l a r ( 1 2 ) , 
 
                                         s i d e :   B o r d e r S i d e ( c o l o r :   C o l o r s . g r e y . s h a d e 2 0 0 ) , 
 
                                     ) , 
 
                                     e l e v a t i o n :   0 , 
 
                                     c h i l d :   E x p a n s i o n T i l e ( 
 
                                         i n i t i a l l y E x p a n d e d :   q u e s t i o n [ ' q u e s t i o n ' ] . t o S t r i n g ( ) . i s E m p t y , 
 
                                         t i t l e :   T e x t ( 
 
                                             q u e s t i o n [ ' q u e s t i o n ' ] . t o S t r i n g ( ) . i s E m p t y 
 
                                                     ?   ' N e w   Q u e s t i o n   $ { i n d e x   +   1 } ' 
 
                                                     :   ' Q $ { i n d e x   +   1 } :   $ { q u e s t i o n [ ' q u e s t i o n ' ] } ' , 
 
                                             s t y l e :   G o o g l e F o n t s . o u t f i t ( f o n t W e i g h t :   F o n t W e i g h t . w 6 0 0 ) , 
 
                                         ) , 
 
                                         t r a i l i n g :   I c o n B u t t o n ( 
 
                                             i c o n :   c o n s t   I c o n ( I c o n s . d e l e t e _ o u t l i n e ,   c o l o r :   C o l o r s . r e d ) , 
 
                                             o n P r e s s e d :   ( )   = >   _ r e m o v e Q u e s t i o n ( i n d e x ) , 
 
                                         ) , 
 
                                         c h i l d r e n :   [ 
 
                                             P a d d i n g ( 
 
                                                 p a d d i n g :   c o n s t   E d g e I n s e t s . a l l ( 1 6 ) , 
 
                                                 c h i l d :   C o l u m n ( 
 
                                                     c r o s s A x i s A l i g n m e n t :   C r o s s A x i s A l i g n m e n t . s t a r t , 
 
                                                     c h i l d r e n :   [ 
 
                                                         T e x t F o r m F i e l d ( 
 
                                                             i n i t i a l V a l u e :   q u e s t i o n [ ' q u e s t i o n ' ] , 
 
                                                             d e c o r a t i o n :   c o n s t   I n p u t D e c o r a t i o n ( 
 
                                                                 l a b e l T e x t :   ' Q u e s t i o n   T e x t ' , 
 
                                                                 b o r d e r :   O u t l i n e I n p u t B o r d e r ( ) , 
 
                                                                 a l i g n L a b e l W i t h H i n t :   t r u e , 
 
                                                             ) , 
 
                                                             m a x L i n e s :   2 , 
 
                                                             o n C h a n g e d :   ( v a l )   { 
 
                                                                 q u e s t i o n [ ' q u e s t i o n ' ]   =   v a l ; 
 
                                                                 / /   F o r c e   r e b u i l d   t o   u p d a t e   t i t l e ?   N o   n e e d   f o r   p e r f 
 
                                                             } , 
 
                                                         ) , 
 
                                                         c o n s t   S i z e d B o x ( h e i g h t :   1 6 ) , 
 
                                                         c o n s t   T e x t ( ' O p t i o n s : ' ) , 
 
                                                         c o n s t   S i z e d B o x ( h e i g h t :   8 ) , 
 
                                                         . . . L i s t . g e n e r a t e ( 4 ,   ( o p t I n d e x )   { 
 
                                                             r e t u r n   P a d d i n g ( 
 
                                                                 p a d d i n g :   c o n s t   E d g e I n s e t s . o n l y ( b o t t o m :   8 ) , 
 
                                                                 c h i l d :   R o w ( 
 
                                                                     c h i l d r e n :   [ 
 
                                                                         R a d i o < i n t > ( 
 
                                                                             v a l u e :   o p t I n d e x , 
 
                                                                             g r o u p V a l u e :   q u e s t i o n [ ' c o r r e c t _ o p t i o n ' ] , 
 
                                                                             o n C h a n g e d :   ( v a l )   { 
 
                                                                                 s e t S t a t e ( ( )   { 
 
                                                                                     q u e s t i o n [ ' c o r r e c t _ o p t i o n ' ]   =   v a l ; 
 
                                                                                 } ) ; 
 
                                                                             } , 
 
                                                                         ) , 
 
                                                                         E x p a n d e d ( 
 
                                                                             c h i l d :   T e x t F o r m F i e l d ( 
 
                                                                                 i n i t i a l V a l u e : 
 
                                                                                         q u e s t i o n [ ' o p t i o n s ' ] [ o p t I n d e x ] , 
 
                                                                                 d e c o r a t i o n :   I n p u t D e c o r a t i o n ( 
 
                                                                                     i s D e n s e :   t r u e , 
 
                                                                                     c o n t e n t P a d d i n g :   c o n s t   E d g e I n s e t s . a l l ( 
 
                                                                                         1 2 , 
 
                                                                                     ) , 
 
                                                                                     h i n t T e x t :   ' O p t i o n   $ { o p t I n d e x   +   1 } ' , 
 
                                                                                     b o r d e r :   c o n s t   O u t l i n e I n p u t B o r d e r ( ) , 
 
                                                                                 ) , 
 
                                                                                 o n C h a n g e d :   ( v a l )   { 
 
                                                                                     q u e s t i o n [ ' o p t i o n s ' ] [ o p t I n d e x ]   =   v a l ; 
 
                                                                                 } , 
 
                                                                             ) , 
 
                                                                         ) , 
 
                                                                     ] , 
 
                                                                 ) , 
 
                                                             ) ; 
 
                                                         } ) , 
 
                                                         T e x t ( 
 
                                                             ' S e l e c t   t h e   r a d i o   b u t t o n   n e x t   t o   t h e   c o r r e c t   a n s w e r . ' , 
 
                                                             s t y l e :   G o o g l e F o n t s . o u t f i t ( 
 
                                                                 f o n t S i z e :   1 2 , 
 
                                                                 c o l o r :   C o l o r s . g r e y [ 6 0 0 ] , 
 
                                                                 f o n t S t y l e :   F o n t S t y l e . i t a l i c , 
 
                                                             ) , 
 
                                                         ) , 
 
                                                     ] , 
 
                                                 ) , 
 
                                             ) , 
 
                                         ] , 
 
                                     ) , 
 
                                 ) ; 
 
                             } , 
 
                         ) , 
 
         ) ; 
 
     } 
 
 } 
 
 
