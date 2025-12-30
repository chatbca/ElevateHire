import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/clay_sidebar.dart';
import '../../resume/presentation/template_selection_screen.dart';
import '../../aptitude/presentation/screens/aptitude_home_screen.dart';
import 'student_home_screen.dart';

class StudentDashboardScreen extends StatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  int _selectedIndex = 0;
  bool _isSidebarCollapsed = false;

  final List<Widget> _screens = [
    const StudentHomeScreen(),
    const Center(child: Text('My Profile Placeholder')),
    const TemplateSelectionScreen(), // Resume Builder
    const AptitudeHomeScreen(), // Aptitude Center
    const Center(child: Text('Skill Courses Placeholder')),
    const Center(child: Text('Job Listings Placeholder')),
    const Center(child: Text('Achievements Placeholder')),
    const Center(child: Text('Mock Interview Placeholder')),
    const AptitudeHomeScreen(), // Mock Tests (same as Aptitude Center for now)
    const Center(child: Text('Progress Reports Placeholder')),
    const Center(child: Text('Messaging Placeholder')),
    const Center(child: Text('Events Placeholder')),
    const Center(child: Text('Settings Placeholder')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: Row(
          children: [
            // Sidebar
            ClaySidebar(
              selectedIndex: _selectedIndex,
              isCollapsed: _isSidebarCollapsed,
              onToggleCollapse: () {
                setState(() => _isSidebarCollapsed = !_isSidebarCollapsed);
              },
              onItemSelected: (index) {
                if (index == 13) {
                  // Logout
                  _handleLogout();
                } else {
                  setState(() {
                    _selectedIndex = index;
                  });
                }
              },
            ),

            // Main Content Area
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _screens.length > _selectedIndex
                    ? _screens[_selectedIndex]
                    : const Center(child: Text('Page Not Found')),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: kDebugMode
          ? FloatingActionButton(
              onPressed: () {
                final user = Supabase.instance.client.auth.currentUser;
                print(user?.toJson()); // Console log
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Debug: User Info'),
                    content: SingleChildScrollView(
                      child: SelectableText(
                        'ID: ${user?.id}\n'
                        'Email: ${user?.email}\n'
                        'Role (Metadata): ${user?.userMetadata?['role']}\n'
                        'Metadata: ${user?.userMetadata.toString()}',
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              },
              child: const Icon(Icons.bug_report),
            )
          : null,
    );
  }

  bool get kDebugMode => true; // Force enable for now

  Future<void> _handleLogout() async {
    await Supabase.instance.client.auth.signOut();
  }
}
