import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import 'student_mock_providers.dart';
import '../../domain/mock_interview_models.dart';
import 'active_mock_session_screen.dart';

class StudentMocksScreen extends ConsumerStatefulWidget {
  const StudentMocksScreen({super.key});

  @override
  ConsumerState<StudentMocksScreen> createState() => _StudentMocksScreenState();
}

class _StudentMocksScreenState extends ConsumerState<StudentMocksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 600;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 12 : 20,
                vertical: 8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          'Mock Interviews',
                          style: GoogleFonts.poppins(
                            fontSize: isSmallScreen ? 18 : 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: TabBar(
                      controller: _tabController,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white70,
                      labelStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: GoogleFonts.poppins(fontSize: 14),
                      indicatorColor: Colors.white,
                      indicatorWeight: 3,
                      tabs: const [
                        Tab(text: "Available"),
                        Tab(text: "History"),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [_AvailableMocksList(), _MockHistoryList()],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

class _AvailableMocksList extends ConsumerWidget {
  const _AvailableMocksList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mocksAsync = ref.watch(availableMocksProvider);
    final historyAsync = ref.watch(studentMockAttemptsProvider);

    return mocksAsync.when(
      data: (mocks) {
        if (mocks.isEmpty) {
          return Center(
            child: Text(
              "No mock interviews available yet.",
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: mocks.length,
          itemBuilder: (context, index) {
            final mock = mocks[index];
            final size = MediaQuery.of(context).size;
            final isSmallScreen = size.width < 600;

            bool hasAttempted = false;
            if (historyAsync.hasValue) {
              hasAttempted = historyAsync.value!.any(
                (a) => a.mockId == mock.id,
              );
            }

            final colors = [
              [const Color(0xFF8B5CF6), const Color(0xFF6D28D9)],
              [const Color(0xFF6EC9F5), const Color(0xFF4A90E2)],
              [const Color(0xFFF97316), const Color(0xFFD97706)],
              [const Color(0xFF10B981), const Color(0xFF059669)],
            ];
            final gradient = colors[index % colors.length];

            return Card(
              margin: EdgeInsets.only(bottom: isSmallScreen ? 12 : 16),
              elevation: 3,
              shadowColor: gradient[0].withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [gradient[0].withOpacity(0.1), Colors.white],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: gradient[0].withOpacity(0.2),
                    width: 1.5,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(isSmallScreen ? 10 : 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: gradient),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.video_camera_front,
                              color: Colors.white,
                              size: isSmallScreen ? 24 : 28,
                            ),
                          ),
                          SizedBox(width: isSmallScreen ? 12 : 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mock.title,
                                  style: GoogleFonts.poppins(
                                    fontSize: isSmallScreen ? 16 : 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  mock.description ?? 'No description',
                                  style: GoogleFonts.poppins(
                                    fontSize: isSmallScreen ? 12 : 14,
                                    color: Colors.black54,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isSmallScreen ? 12 : 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: gradient[0].withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: gradient[0].withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  size: 16,
                                  color: gradient[0],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${mock.timeLimitMinutes} mins',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: gradient[0],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (hasAttempted) ...[
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    size: 16,
                                    color: Colors.blue.shade700,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Attempted',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: isSmallScreen ? 12 : 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: hasAttempted
                              ? null
                              : () => _startMock(context, ref, mock),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: gradient[0],
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              vertical: isSmallScreen ? 12 : 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            hasAttempted ? 'Already Attempted' : 'Start Mock',
                            style: GoogleFonts.poppins(
                              fontSize: isSmallScreen ? 14 : 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text("Error: $e")),
    );
  }

  Future<void> _startMock(
    BuildContext context,
    WidgetRef ref,
    MockDefinition mock,
  ) async {
    final attemptId = const Uuid().v4();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ActiveMockSessionScreen(attemptId: attemptId, mockId: mock.id),
      ),
    );
  }
}

class _MockHistoryList extends ConsumerWidget {
  const _MockHistoryList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(studentMockAttemptsProvider);

    return historyAsync.when(
      data: (attempts) {
        if (attempts.isEmpty) {
          return const Center(child: Text("No history yet."));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: attempts.length,
          itemBuilder: (context, index) {
            final attempt = attempts[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const Icon(Icons.history),
                title: Text(attempt.mockTitle ?? 'Mock Interview'),
                subtitle: Text('Score: ${attempt.totalScore ?? "Pending"}'),
                trailing: Text(
                  attempt.submittedAt != null
                      ? '${attempt.submittedAt!.day}/${attempt.submittedAt!.month}'
                      : '',
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text("Error: $e")),
    );
  }
}
