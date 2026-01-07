import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/interview_models.dart';
import '../interview_providers.dart';
import 'faculty_review_screen.dart';

class StudentAnalyticsScreen extends ConsumerStatefulWidget {
  const StudentAnalyticsScreen({super.key});

  @override
  ConsumerState<StudentAnalyticsScreen> createState() =>
      _StudentAnalyticsScreenState();
}

class _StudentAnalyticsScreenState
    extends ConsumerState<StudentAnalyticsScreen> {
  @override
  Widget build(BuildContext context) {
    // We need a provider that fetches ALL interviews.
    // Creating a FutureBuilder for now directly calling repo.
    final repo = ref.watch(interviewRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Student Analytics')),
      body: FutureBuilder<List<InterviewAttempt>>(
        future: repo.getAllInterviews(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final attempts = snapshot.data ?? [];
          if (attempts.isEmpty) {
            return const Center(child: Text("No interviews recorded yet."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: attempts.length,
            itemBuilder: (context, index) {
              final attempt = attempts[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(
                    attempt.question?.questionText ?? "Unknown Question",
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    "Student ID: ${attempt.studentId.substring(0, 8)}... \nDate: ${attempt.createdAt.toLocal().toString().split(' ')[0]}",
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: attempt.status == 'Reviewed'
                              ? Colors.green
                              : Colors.orange,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          attempt.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Score: ${attempt.facultyScore ?? attempt.scoreJson['total'] ?? '-'}/10",
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FacultyReviewScreen(attempt: attempt),
                      ),
                    ).then((_) => setState(() {})); // Refresh on return
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
