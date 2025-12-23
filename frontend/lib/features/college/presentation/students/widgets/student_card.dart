import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/theme/app_theme.dart';

class StudentCard extends StatelessWidget {
  final Map<String, dynamic> student;
  final bool isSelected;
  final VoidCallback onTap;
  final Function(bool) onSelect;
  final VoidCallback onMessage;
  final VoidCallback onAssignTest;

  const StudentCard({
    super.key,
    required this.student,
    required this.isSelected,
    required this.onTap,
    required this.onSelect,
    required this.onMessage,
    required this.onAssignTest,
  });

  @override
  Widget build(BuildContext context) {
    // Extract data from the new structure - handle null student_profiles
    final studentProfile = student['student_profiles'] is List 
        ? (student['student_profiles'] as List).isNotEmpty 
            ? (student['student_profiles'] as List)[0] 
            : null
        : student['student_profiles'];
    
    final organization = student['organizations'] is List
        ? (student['organizations'] as List).isNotEmpty
            ? (student['organizations'] as List)[0]
            : null
        : student['organizations'];
    
    final placementStatus = studentProfile?['placement_status'] ?? 'seeking';
    final cgpa = studentProfile?['cgpa'] ?? 0.0;
    final usn = studentProfile?['usn'] ?? 'N/A';
    final semester = studentProfile?['semester'] ?? 0;
    final placedCompany = studentProfile?['placed_company'] ?? '';
    final placedPackage = studentProfile?['placed_package'] ?? 0;
    
    final fullName = student['full_name'] ?? 'Unknown';
    final email = student['email'] ?? '';
    final phone = student['phone'] ?? '';
    
    // Mock data for skills (since we don't have this in the current structure)
    final verifiedSkills = <String>['Java', 'Python']; // Mock data
    final totalSkills = <String>['Java', 'Python', 'JavaScript', 'React']; // Mock data
    
    // Calculate profile completion based on real data
    int profileCompletion = 0;
    if (fullName.isNotEmpty) profileCompletion += 15;
    if (email.isNotEmpty) profileCompletion += 15;
    if (phone.isNotEmpty) profileCompletion += 15;
    if (usn != 'N/A' && usn.isNotEmpty && !usn.startsWith('USN')) profileCompletion += 20;
    if (cgpa > 0) profileCompletion += 20;
    if (placementStatus != 'seeking') profileCompletion += 15;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppTheme.primaryColor : Colors.grey[200]!,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with selection and status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Checkbox(
                      value: isSelected,
                      onChanged: (value) => onSelect(value ?? false),
                      visualDensity: VisualDensity.compact,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(placementStatus).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getStatusLabel(placementStatus),
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: _getStatusColor(placementStatus),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Student Avatar and Name
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                      child: Text(
                        fullName[0].toUpperCase(),
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullName,
                            style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            usn,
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
                
                const SizedBox(height: 16),
                
                // Department and Batch
                Text(
                  'Computer Science • 2024-26', // Mock data for now
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Key Stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatItem('CGPA', cgpa.toString(), Colors.blue),
                    _buildStatItem('Profile', '$profileCompletion%', Colors.green),
                    _buildStatItem('Skills', '${verifiedSkills.length}/${totalSkills.length}', Colors.orange),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Skills Preview
                if (verifiedSkills.isNotEmpty) ...[
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: verifiedSkills.take(3).map((skill) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          skill,
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.green[700],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                ],
                
                // Placement Status
                if (placementStatus == 'placed') ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.work_rounded, size: 16, color: Colors.green),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Placed at ${placedCompany.isNotEmpty ? placedCompany : 'Unknown Company'}',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.green[700],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getPlacementStatusColor(placementStatus).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getPlacementStatusIcon(placementStatus),
                          size: 16,
                          color: _getPlacementStatusColor(placementStatus),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _getPlacementStatusLabel(placementStatus),
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _getPlacementStatusColor(placementStatus),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                const Spacer(),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onMessage,
                        icon: const Icon(Icons.message_rounded, size: 14),
                        label: const Text('Message'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          textStyle: GoogleFonts.outfit(fontSize: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onAssignTest,
                        icon: const Icon(Icons.assignment_rounded, size: 14),
                        label: const Text('Test'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          textStyle: GoogleFonts.outfit(fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'verified':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'verified':
        return 'VERIFIED';
      case 'pending':
        return 'PENDING';
      default:
        return 'UNKNOWN';
    }
  }

  Color _getPlacementStatusColor(String status) {
    switch (status) {
      case 'placed':
        return Colors.green;
      case 'interviewing':
        return Colors.blue;
      case 'seeking':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getPlacementStatusIcon(String status) {
    switch (status) {
      case 'placed':
        return Icons.work_rounded;
      case 'interviewing':
        return Icons.video_call_rounded;
      case 'seeking':
        return Icons.search_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  String _getPlacementStatusLabel(String status) {
    switch (status) {
      case 'interviewing':
        return 'In Interview Process';
      case 'seeking':
        return 'Seeking Opportunities';
      default:
        return 'Status Unknown';
    }
  }
}