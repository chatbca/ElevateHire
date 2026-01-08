import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'mock_interview_providers.dart';
import '../../domain/mock_interview_models.dart';
import 'mock_submissions_screen.dart';
import 'create_mock_screen.dart'; // We will build this next

class ManageMocksScreen extends ConsumerStatefulWidget {
  const ManageMocksScreen({super.key});

  @override
  ConsumerState<ManageMocksScreen> createState() => _ManageMocksScreenState();
}

class _ManageMocksScreenState extends ConsumerState<ManageMocksScreen> {
  @override
  Widget build(BuildContext context) {
    final mocksAsync = ref.watch(mockDefinitionsProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          'Mock Interviews',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateMockScreen()),
          ).then((_) => ref.refresh(mockDefinitionsProvider));
        },
        label: const Text('Create Mock'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.blue.shade800,
      ),
      body: mocksAsync.when(
        data: (mocks) {
          if (mocks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 64,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No Mock Interviews Created",
                    style: GoogleFonts.poppins(color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: mocks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (ctx, index) {
              final mock = mocks[index];
              return _MockCard(mock: mock, ref: ref);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("Error: $e")),
      ),
    );
  }
}

class _MockCard extends StatelessWidget {
  final MockDefinition mock;
  final WidgetRef ref;

  const _MockCard({required this.mock, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.assignment, color: Colors.blue.shade800),
        ),
        title: Text(
          mock.title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mock.description != null)
              Text(
                mock.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.timer, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  "${mock.timeLimitMinutes} mins",
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(width: 12),
                Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                // Simple date format
                Text(
                  mock.createdAt.toLocal().toString().split(' ')[0],
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.visibility_outlined, color: Colors.blue),
              tooltip: "View Submissions",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MockSubmissionsScreen(
                      mockId: mock.id,
                      mockTitle: mock.title,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () async {
                // Confirm Dialog
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text("Delete Mock?"),
                    content: const Text(
                      "This cannot be undone. Student attempts will be purged.",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text(
                          "Delete",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await ref.read(mockRepositoryProvider).deleteMock(mock.id);
                  ref.refresh(mockDefinitionsProvider);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
