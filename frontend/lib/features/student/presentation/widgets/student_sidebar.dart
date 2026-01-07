import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';

class StudentSidebar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final bool isCollapsed;
  final VoidCallback onToggleCollapse;
  final bool isMobile; // New parameter

  const StudentSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.isCollapsed,
    required this.onToggleCollapse,
    this.isMobile = false, // Default to false
  });

  @override
  State<StudentSidebar> createState() => _StudentSidebarState();
}

class _StudentSidebarState extends State<StudentSidebar> {
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: widget.isCollapsed ? 120 : 400,
      height: double.infinity,
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo Area
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: widget.isCollapsed
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Column(
              children: [
                const SizedBox(height: 12),
                InkWell(
                  onTap: widget.onToggleCollapse,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.keyboard_double_arrow_right_rounded,
                      color: Colors.grey,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
            secondChild: Container(
              padding: EdgeInsets.zero,
              width: 400,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  // Toggle Button aligned to right
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: IconButton(
                        onPressed: widget.onToggleCollapse,
                        visualDensity: VisualDensity.compact,
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.keyboard_double_arrow_left_rounded,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Logo
                  SizedBox(
                    width: 300,
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  Text(
                    'ElevateHire',
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                      height: 0.9,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    'Student Portal',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[500],
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildSectionHeader('Dashboard'),
                _buildNavItem(0, 'Home', Icons.dashboard_rounded),
                _buildNavItem(1, 'My Profile', Icons.person_rounded),

                const SizedBox(height: 24),
                _buildSectionHeader('Career Tools'),
                _buildNavItem(2, 'Resume Builder', Icons.description_rounded),
                _buildNavItem(3, 'Job Applications', Icons.work_rounded),
                _buildNavItem(4, 'Interview Prep', Icons.video_call_rounded),
                _buildNavItem(5, 'Skill Assessments', Icons.assignment_rounded),

                const SizedBox(height: 24),
                _buildSectionHeader('Learning & Growth'),
                _buildNavItem(6, 'Learning Paths', Icons.school_rounded),
                _buildNavItem(
                  7,
                  'Certifications',
                  Icons.workspace_premium_rounded,
                ),
                _buildNavItem(
                  8,
                  'Practice Arena',
                  Icons.sports_esports_rounded,
                ),
                _buildNavItem(
                  9,
                  'College Admin',
                  Icons.admin_panel_settings_rounded,
                ),

                const SizedBox(height: 24),
                _buildSectionHeader('Events & Opportunities'),
                _buildNavItem(10, 'Campus Events', Icons.event_rounded),
                _buildNavItem(11, 'Hackathons', Icons.code_rounded),
                _buildNavItem(12, 'Workshops', Icons.build_rounded),
                _buildNavItem(13, 'Webinars', Icons.record_voice_over_rounded),

                const SizedBox(height: 24),
                _buildSectionHeader('Network & Connect'),
                _buildNavItem(
                  14,
                  'Alumni Network',
                  Icons.connect_without_contact_rounded,
                ),
                _buildNavItem(15, 'Mentorship', Icons.psychology_rounded),
                _buildNavItem(16, 'Study Groups', Icons.group_rounded),
                _buildNavItem(17, 'My Network', Icons.network_locked_rounded),

                const SizedBox(height: 24),
                _buildSectionHeader('Progress & Analytics'),
                _buildNavItem(18, 'My Progress', Icons.trending_up_rounded),
                _buildNavItem(19, 'Achievements', Icons.emoji_events_rounded),
                _buildNavItem(20, 'Skill Analytics', Icons.bar_chart_rounded),
                _buildNavItem(21, 'Notifications', Icons.notifications_rounded),
              ],
            ),
          ),

          // Settings & Logout
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildNavItem(22, 'Settings', Icons.settings_rounded),
                const SizedBox(height: 8),
                _buildNavItem(
                  23,
                  'Logout',
                  Icons.logout_rounded,
                  isDestructive: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    if (widget.isCollapsed) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey[400],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    String title,
    IconData icon, {
    bool isDestructive = false,
  }) {
    final isSelected = widget.selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => widget.onItemSelected(index),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              horizontal: widget.isCollapsed ? 0 : 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryColor.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: widget.isCollapsed
                ? Center(
                    child: Icon(
                      icon,
                      size: 24,
                      color: isDestructive
                          ? Colors.red[400]
                          : isSelected
                          ? AppTheme.primaryColor
                          : Colors.grey[500],
                    ),
                  )
                : Row(
                    children: [
                      Icon(
                        icon,
                        size: 22,
                        color: isDestructive
                            ? Colors.red[400]
                            : isSelected
                            ? AppTheme.primaryColor
                            : Colors.grey[500],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isDestructive
                                ? Colors.red[400]
                                : isSelected
                                ? AppTheme.primaryColor
                                : Colors.grey[600],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected) ...[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
