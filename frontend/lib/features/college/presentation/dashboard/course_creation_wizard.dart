import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../student/data/learning_repository.dart';
import '../../../student/domain/learning_course.dart';

class PathCreationWizard extends ConsumerStatefulWidget {
  final LearningCourse? courseToEdit;
  const PathCreationWizard({super.key, this.courseToEdit});

  @override
  ConsumerState<PathCreationWizard> createState() => _PathCreationWizardState();
}

class _PathCreationWizardState extends ConsumerState<PathCreationWizard> {
  int _currentStep = 0;
  bool _isLoading = false;

  // Step 1: Basic Info
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _providerController = TextEditingController(); // New: Provider Name
  String _selectedCategory = 'Technology';
  String _selectedDifficulty = 'Beginner';
  List<String> _tags = []; // Removed final to allow reassignment if needed
  final _tagController = TextEditingController();

  // Step 2: Curriculum
  List<CourseSection> _sections = [];

  // Data
  final List<String> _categories = [
    'Technology',
    'Business',
    'Design',
    'Finance',
    'Soft Skills',
  ];
  final List<String> _difficulties = ['Beginner', 'Intermediate', 'Advanced'];

  @override
  void initState() {
    super.initState();
    if (widget.courseToEdit != null) {
      _initEditMode();
    }
  }

  void _initEditMode() {
    final c = widget.courseToEdit!;
    _titleController.text = c.title;
    _descController.text = c.description;
    _priceController.text = c.price.toString();
    _providerController.text = c.providerName;
    _selectedCategory = _categories.contains(c.category)
        ? c.category
        : 'Technology';
    _selectedDifficulty = _difficulties.contains(c.difficulty)
        ? c.difficulty
        : 'Beginner';
    _tags = List.from(c.tags);
    // Deep copy sections to avoid modifying the provider directly until save
    _sections = c.sections
        .map(
          (s) => CourseSection(
            id: s.id,
            title: s.title,
            lectures: List.from(s.lectures),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.courseToEdit != null;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Learning Path' : 'Create New Path',
          style: GoogleFonts.outfit(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_currentStep + 1) / 3,
            backgroundColor: Colors.grey[100],
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
          ),
        ),
      ),
      body: Stepper(
        type: StepperType.horizontal,
        currentStep: _currentStep,
        onStepContinue: _nextStep,
        onStepCancel: _prevStep,
        elevation: 0,
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: details.onStepContinue,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppTheme.primaryColor,
                    ),
                    child: Text(
                      _currentStep == 2
                          ? (_isLoading
                                ? 'Saving...'
                                : (isEditing ? 'Update Path' : 'Publish Path'))
                          : 'Next Step',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                if (_currentStep > 0) ...[
                  const SizedBox(width: 16),
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: Text(
                      'Back',
                      style: GoogleFonts.outfit(color: Colors.grey),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('Basics'),
            content: _buildBasicInfoStep(),
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.editing,
          ),
          Step(
            title: const Text(
              'Curriculum',
            ), // Changed from Curriculum to Timeline/Curriculum
            content: _buildCurriculumStep(),
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.editing,
          ),
          Step(
            title: const Text('Review'),
            content: _buildReviewStep(),
            isActive: _currentStep >= 2,
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Path Title',
            border: OutlineInputBorder(),
            hintText: 'e.g., Full Stack Java Developer',
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _descController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Description',
            border: OutlineInputBorder(),
            hintText: 'What will students learn in this path?',
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _providerController,
          decoration: const InputDecoration(
            labelText: 'Provider Name',
            border: OutlineInputBorder(),
            hintText: 'e.g., ElevateHire, Google, etc.',
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedDifficulty,
                items: _difficulties
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedDifficulty = v!),
                decoration: const InputDecoration(
                  labelText: 'Difficulty',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Price (₹)',
                  border: OutlineInputBorder(),
                  hintText: '0 for Free',
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _tagController,
                decoration: InputDecoration(
                  labelText: 'Add Tags',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addTag,
                  ),
                ),
                onSubmitted: (_) => _addTag(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _tags
              .map(
                (tag) => Chip(
                  label: Text(tag),
                  onDeleted: () => setState(() => _tags.remove(tag)),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  void _addTag() {
    if (_tagController.text.isNotEmpty) {
      setState(() {
        _tags.add(_tagController.text);
        _tagController.clear();
      });
    }
  }

  Widget _buildCurriculumStep() {
    return Column(
      children: [
        if (_sections.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey[300]!,
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                const Icon(Icons.map_outlined, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('Start building your learning path'),
                const SizedBox(height: 8),
                const Text(
                  'Break down the path into Weeks/Modules',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: _addSection,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Week 1'),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _sections.length + 1,
            itemBuilder: (context, index) {
              if (index == _sections.length) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: OutlinedButton.icon(
                    onPressed: _addSection,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Week / Module'),
                  ),
                );
              }
              final section = _sections[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ExpansionTile(
                  key: ValueKey(section.id), // Important for reordering/updates
                  title: Text(
                    section.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  children: [
                    ...section.lectures.map(
                      (l) => ListTile(
                        leading: const Icon(Icons.play_circle_outline),
                        title: Text(l.title),
                        subtitle: Text('${l.durationMinutes} mins'),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.add, color: Colors.blue),
                      title: const Text(
                        'Add Learning Unit (Video/Quiz)',
                        style: TextStyle(color: Colors.blue),
                      ),
                      onTap: () => _addLecture(index),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildReviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ready to Publish?',
          style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildReviewRow('Title', _titleController.text),
        _buildReviewRow('Provider', _providerController.text),
        _buildReviewRow('Category', _selectedCategory),
        _buildReviewRow(
          'Price',
          _priceController.text.isEmpty ? 'Free' : '₹${_priceController.text}',
        ),
        _buildReviewRow('Timeline', '${_sections.length} Weeks/Modules'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.blue),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Your path will be live immediately for students to enroll.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _addSection() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController(
          text: 'Week ${_sections.length + 1}: ',
        );
        return AlertDialog(
          title: const Text('New Module'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Module Title',
              hintText: 'e.g. Week 1: Java Basics',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  setState(() {
                    _sections.add(
                      CourseSection(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: controller.text,
                        lectures: [],
                      ),
                    );
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _addLecture(int sectionIndex) {
    showDialog(
      context: context,
      builder: (context) {
        final titleCtrl = TextEditingController();
        final durCtrl = TextEditingController();
        final urlCtrl = TextEditingController();
        return AlertDialog(
          title: const Text('Add Unit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: durCtrl,
                decoration: const InputDecoration(labelText: 'Duration (mins)'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: urlCtrl, // Placeholder for URL
                decoration: const InputDecoration(
                  labelText: 'Content URL (YouTube/PDF)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (titleCtrl.text.isNotEmpty) {
                  setState(() {
                    _sections[sectionIndex].lectures.add(
                      CourseLecture(
                        id: DateTime.now().millisecondsSinceEpoch
                            .toString(), // Temp ID
                        title: titleCtrl.text,
                        type: 'video', // Default
                        durationMinutes: int.tryParse(durCtrl.text) ?? 10,
                        contentUrl: urlCtrl.text,
                      ),
                    );
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      _savePath();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  Future<void> _savePath() async {
    setState(() => _isLoading = true);

    // Explicit provider fallback
    final providerName = _providerController.text.isNotEmpty
        ? _providerController.text
        : 'ElevateHire Admin';

    final courseWithUpdates = LearningCourse(
      // Use existing ID if editing, else generate new
      id:
          widget.courseToEdit?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      description: _descController.text,
      providerName: providerName,
      providerLogo: widget.courseToEdit?.providerLogo ?? '',
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      durationHours: _sections.length * 5, // Rough estimate
      rating: widget.courseToEdit?.rating ?? 0.0,
      studentsEnrolled: widget.courseToEdit?.studentsEnrolled ?? 0,
      hasCertificate: true,
      price: double.tryParse(_priceController.text) ?? 0,
      tags: _tags,
      sections: _sections,
    );

    try {
      if (widget.courseToEdit != null) {
        await ref
            .read(learningRepositoryProvider)
            .updateCourse(courseWithUpdates);
      } else {
        await ref.read(learningRepositoryProvider).addCourse(courseWithUpdates);
      }

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.courseToEdit != null ? 'Path Updated!' : 'Path Published!',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
