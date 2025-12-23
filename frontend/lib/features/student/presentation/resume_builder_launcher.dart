import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../resume/presentation/resume_editor_screen.dart';
import 'custom_template_builder_screen.dart';

class ResumeBuilderLauncher extends ConsumerStatefulWidget {
  const ResumeBuilderLauncher({super.key});

  @override
  ConsumerState<ResumeBuilderLauncher> createState() => _ResumeBuilderLauncherState();
}

class _ResumeBuilderLauncherState extends ConsumerState<ResumeBuilderLauncher> {
  final List<Map<String, dynamic>> _templates = [
    {
      'id': 'modern',
      'name': 'Modern Blue',
      'description': 'Clean two-column layout with blue accents and sidebar',
      'preview': 'assets/resume_templates/modern.png',
      'color': Colors.blue,
      'isCustom': false,
    },
    {
      'id': 'classic',
      'name': 'Classic Minimal',
      'description': 'Traditional single-column format with clean typography',
      'preview': 'assets/resume_templates/classic.png',
      'color': Colors.green,
      'isCustom': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          'Resume Builder',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.description_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Build Your Professional Resume',
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Choose from professional templates or create your own custom design',
                              style: GoogleFonts.outfit(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Custom Template Builder Section (Moved to Top)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.orange.shade400,
                    Colors.deepOrange.shade600,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.palette_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Custom Template Builder',
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'FEATURED',
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Create your own unique resume design with custom colors, fonts, and layouts',
                          style: GoogleFonts.outfit(
                            color: Colors.white.withValues(alpha: 0.95),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CustomTemplateBuilderScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: Text(
                      'Create Custom',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.deepOrange,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Templates Section
            Text(
              'Professional Templates',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose from our collection of professionally designed templates',
              style: GoogleFonts.outfit(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Template Grid with Previews
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 0.75,
              ),
              itemCount: _templates.length,
              itemBuilder: (context, index) {
                final template = _templates[index];
                return _buildTemplateCard(template);
              },
            ),
            
            const SizedBox(height: 40),
            
            // Features Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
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
                    'Resume Builder Features',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildFeatureItem(
                    Icons.auto_awesome_rounded,
                    'AI-Powered Content',
                    'Get suggestions for skills, experience, and achievements',
                    Colors.blue,
                  ),
                  _buildFeatureItem(
                    Icons.download_rounded,
                    'Multiple Formats',
                    'Download as PDF, Word, or share online',
                    Colors.green,
                  ),
                  _buildFeatureItem(
                    Icons.palette_rounded,
                    'Customizable Design',
                    'Adjust colors, fonts, and layout to match your style',
                    Colors.purple,
                  ),
                  _buildFeatureItem(
                    Icons.sync_rounded,
                    'Auto-Save & Sync',
                    'Your resume is automatically saved and synced across devices',
                    Colors.orange,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplateCard(Map<String, dynamic> template) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResumeEditorScreen(
              templateId: template['id'],
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Template Preview with Mock Resume Layout
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: template['color'].withValues(alpha: 0.05),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Stack(
                  children: [
                    // Mock Resume Preview
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: _buildMockResumePreview(template),
                    ),
                    // Hover Effect
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: template['color'].withValues(alpha: 0.1),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: template['color'],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Preview',
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Template Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template['name'],
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      template['description'],
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: template['color'].withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Use Template',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: template['color'],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMockResumePreview(Map<String, dynamic> template) {
    final color = template['color'] as Color;
    final templateId = template['id'] as String;
    
    if (templateId == 'modern') {
      return _buildModernPreview(color);
    } else {
      return _buildClassicPreview(color);
    }
  }

  Widget _buildModernPreview(Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          // Modern Header with Profile and Contact
          Container(
            height: 45,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                const SizedBox(width: 8),
                // Profile Picture
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person,
                    color: color,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 8),
                // Name and Title
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 10,
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        height: 7,
                        width: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Two Column Content
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Sidebar
                Container(
                  width: 50,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Contact Section
                      Container(
                        height: 6,
                        width: 35,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(height: 2, width: 30, color: Colors.grey[600]),
                      const SizedBox(height: 2),
                      Container(height: 2, width: 32, color: Colors.grey[600]),
                      const SizedBox(height: 2),
                      Container(height: 2, width: 28, color: Colors.grey[600]),
                      const SizedBox(height: 8),
                      // Skills Section
                      Container(
                        height: 6,
                        width: 25,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Skill bars
                      for (int i = 0; i < 4; i++) ...[
                        Row(
                          children: [
                            Container(height: 2, width: 20, color: Colors.grey[600]),
                            const SizedBox(width: 2),
                            Container(
                              height: 2,
                              width: 12 - (i * 2),
                              color: color.withValues(alpha: 0.7),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Main Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Experience Section
                      Container(
                        height: 6,
                        width: 50,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Job 1
                      Container(height: 4, width: 60, color: Colors.black87),
                      const SizedBox(height: 2),
                      Container(height: 3, width: 45, color: color.withValues(alpha: 0.7)),
                      const SizedBox(height: 2),
                      Container(height: 2, width: 70, color: Colors.grey[600]),
                      const SizedBox(height: 2),
                      Container(height: 2, width: 65, color: Colors.grey[600]),
                      const SizedBox(height: 6),
                      // Job 2
                      Container(height: 4, width: 55, color: Colors.black87),
                      const SizedBox(height: 2),
                      Container(height: 3, width: 40, color: color.withValues(alpha: 0.7)),
                      const SizedBox(height: 2),
                      Container(height: 2, width: 60, color: Colors.grey[600]),
                      const SizedBox(height: 8),
                      // Education Section
                      Container(
                        height: 6,
                        width: 45,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(height: 4, width: 50, color: Colors.black87),
                      const SizedBox(height: 2),
                      Container(height: 3, width: 35, color: color.withValues(alpha: 0.7)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassicPreview(Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Classic Header - Centered
          Column(
            children: [
              Container(
                height: 12,
                width: 80,
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(height: 3),
              Container(
                height: 6,
                width: 90,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(height: 6),
              // Divider line
              Container(
                height: 1,
                width: double.infinity,
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Professional Summary
          Container(
            height: 6,
            width: 60,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(height: 4),
          Container(height: 2, width: double.infinity, color: Colors.grey[600]),
          const SizedBox(height: 2),
          Container(height: 2, width: 85, color: Colors.grey[600]),
          const SizedBox(height: 2),
          Container(height: 2, width: 75, color: Colors.grey[600]),
          const SizedBox(height: 10),
          // Experience Section
          Container(
            height: 6,
            width: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(height: 1),
          Container(height: 0.5, width: double.infinity, color: color.withValues(alpha: 0.3)),
          const SizedBox(height: 4),
          // Job Entry 1
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(height: 4, width: 45, color: Colors.black87),
              Container(height: 3, width: 35, color: Colors.grey[600]),
            ],
          ),
          const SizedBox(height: 2),
          Container(height: 3, width: 40, color: color.withValues(alpha: 0.7)),
          const SizedBox(height: 2),
          Container(height: 2, width: double.infinity, color: Colors.grey[600]),
          const SizedBox(height: 2),
          Container(height: 2, width: 80, color: Colors.grey[600]),
          const SizedBox(height: 6),
          // Job Entry 2
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(height: 4, width: 50, color: Colors.black87),
              Container(height: 3, width: 30, color: Colors.grey[600]),
            ],
          ),
          const SizedBox(height: 2),
          Container(height: 3, width: 45, color: color.withValues(alpha: 0.7)),
          const SizedBox(height: 2),
          Container(height: 2, width: 90, color: Colors.grey[600]),
          const SizedBox(height: 8),
          // Education Section
          Container(
            height: 6,
            width: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(height: 1),
          Container(height: 0.5, width: double.infinity, color: color.withValues(alpha: 0.3)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(height: 4, width: 55, color: Colors.black87),
              Container(height: 3, width: 25, color: Colors.grey[600]),
            ],
          ),
          const SizedBox(height: 2),
          Container(height: 3, width: 50, color: color.withValues(alpha: 0.7)),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  description,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.grey[600],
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