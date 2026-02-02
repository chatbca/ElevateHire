import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../assessments/recruiter_assessments_screen.dart';
import '../../../networking/presentation/screens/network_screen.dart';
import '../../../college/presentation/dashboard/manage_learning_courses_screen.dart';
import '../../../jobs/presentation/job_posting_screen.dart';
import '../events/recruiter_events_screen.dart';

class RecruiterDashboardScreen extends StatefulWidget {
  const RecruiterDashboardScreen({super.key});

  @override
  State<RecruiterDashboardScreen> createState() =>
      _RecruiterDashboardScreenState();
}

class _RecruiterDashboardScreenState extends State<RecruiterDashboardScreen> {
  int _selectedIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkCompanySetup();
  }

  Future<void> _checkCompanySetup() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final recruiterData = await Supabase.instance.client
          .from('recruiters')
          .select('company_id')
          .eq('id', userId)
          .maybeSingle();

      if (recruiterData == null || recruiterData['company_id'] == null) {
        // No company linked? Redirect to setup
        if (mounted) {
          context.go('/recruiter-setup');
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      // Handle error or just let them see empty dashboard?
      // For now, let's just stop loading so they aren't stuck on white screen
      setState(() => _isLoading = false);
    }
  }

  final List<Widget> _screens = [
    const Center(child: Text('Recruiter Home - Coming Soon')),
    const Center(child: Text('Job Postings - Coming Soon')),
    const Center(child: Text('Candidates - Coming Soon')),
    const ManageLearningCoursesScreen(), // Learning Management
    const RecruiterAssessmentsScreen(), // Assessments Tab
    const RecruiterEventsScreen(), // Events Tab (New)
    const NetworkScreen(), // Network/Messages Tab
    const Center(child: Text('Profile - Coming Soon')),
  ];

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ElevateHire Recruiter',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const JobPostingScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Post Job'),
              backgroundColor: Colors.black87,
              foregroundColor: Colors.white,
            )
          : null,
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.work_outline_rounded),
            selectedIcon: Icon(Icons.work_rounded),
            label: 'Jobs',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Candidates',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school_rounded),
            label: 'Learning',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz_rounded),
            label: 'Assessments', // New Tab
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Network',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
