import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../core/theme/app_theme.dart';

class StudentCard extends StatelessWidget {
  final Map<String, dynamic> student;
  final bool isSelected;
  final VoidCallback onTap;
  final Function(bool) onSelect;
  final VoidCallback onMessage;
  final VoidCallback? onVerify;

  const StudentCard({
    super.key,
    required this.student,
    required this.isSelected,
    required this.onTap,
    required this.onSelect,
    required this.onMessage,
    this.onVerify,
  });

  @override
  Widget build(BuildContext context) {
    // Extract data from the new structure - handle null student_profiles
    final studentProfile = student['student_profiles'] is List
        ? (student['student_profiles'] as List).isNotEmpty
              ? (student['student_profiles'] as List)[0]
              : null
        : student['student_profiles'];

    final usn = studentProfile?['usn'] ?? 'N/A';
    final isVerified = student['is_verified'] ?? false;

    final fullName = student['full_name'] ?? 'Unknown';
    final email = student['email'] ?? '';
    final phone = student['phone'] ?? studentProfile?['phone'] ?? '';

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
                        color: (isVerified ? Colors.green : Colors.orange)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isVerified ? 'VERIFIED' : 'PENDING',
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isVerified ? Colors.green : Colors.orange,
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
                      backgroundColor: AppTheme.primaryColor.withValues(
                        alpha: 0.1,
                      ),
                      child: Text(
                        fullName.isNotEmpty ? fullName[0].toUpperCase() : '?',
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
                  _buildCourseInfo(),
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),

                const SizedBox(height: 12),

                // Email & Phone
                Row(
                  children: [
                    Icon(
                      Icons.email_outlined,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        email.isNotEmpty ? email : 'No Email',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        phone.isNotEmpty ? phone : 'No Phone',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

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
                    if (onVerify != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onVerify,
                          icon: const Icon(
                            Icons.verified_user_outlined,
                            size: 14,
                          ),
                          label: const Text('Verify'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            foregroundColor: Colors.green, // Distinct color
                            side: const BorderSide(
                              color: Colors.green,
                            ), // Green border
                            textStyle: GoogleFonts.outfit(fontSize: 11),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _buildCourseInfo() {
    final programName = student['program']?['name'];
    final departmentName = student['department']?['name'];

    // Prefer program name, fallback to department name, then 'General'
    final displayName = programName ?? departmentName ?? 'General';

    final startYear = student['batch']?['start_year'];
    final endYear = student['batch']?['end_year'];

    if (startYear != null && endYear != null) {
      return '$displayName • $startYear-${endYear.toString().substring(2)}';
    }
    return displayName;
  }
}
