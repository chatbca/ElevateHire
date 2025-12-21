import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import '../data/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(Supabase.instance.client);
});

final studentProfileProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, userId) async {
      return ref.watch(profileRepositoryProvider).getStudentProfile(userId);
    });

class ProfileController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    return null;
  }

  Future<void> updateProfile({
    required String userId,
    required String phone,
    required String collegeId,
    required String department,
    required double cgpa,
    required List<String> skills,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref
          .read(profileRepositoryProvider)
          .updateStudentProfile(
            userId: userId,
            phone: phone,
            collegeId: collegeId,
            department: department,
            cgpa: cgpa,
            skills: skills,
          ),
    );
  }

  Future<void> uploadResume({
    required String userId,
    required List<int> fileBytes,
    required String fileExtension,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref
          .read(profileRepositoryProvider)
          .uploadResume(userId, fileBytes, fileExtension),
    );
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, void>(() {
      return ProfileController();
    });
