import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/resume_model.dart';
import '../data/resume_repository.dart';

// State for the current resume project
final resumeProjectProvider =
    NotifierProvider<ResumeProjectNotifier, ResumeProject?>(
      ResumeProjectNotifier.new,
    );

// State for the currently selected section/element for editing
final selectedIdProvider = NotifierProvider<SelectedIdNotifier, String?>(
  SelectedIdNotifier.new,
);

class SelectedIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  set state(String? value) => super.state = value;
}

class ResumeProjectNotifier extends Notifier<ResumeProject?> {
  final ResumeRepository _repository = ResumeRepository();

  @override
  ResumeProject? build() {
    return null;
  }

  Future<void> loadProject(String projectId, {String? templateId}) async {
    // In a real app, this would load from DB.
    // For now, if projectId is 'new', create a fresh one.

    // final project = await _repository.getProject(projectId);
    // state = project;

    // Temporary mock for development
    if (projectId == 'new') {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      // Fallback for dev if no user is logged in, or use a mock ID
      final safeUserId = userId ?? 'mock-user-id';

      var project = ResumeProject.withExampleData(safeUserId);

      if (templateId != null) {
        project = project.copyWith(
          design: project.design.copyWith(templateId: templateId),
        );
      }
      state = project;
    }
  }

  void updateGlobalDesign(GlobalDesign newDesign) {
    if (state == null) return;
    state = state!.copyWith(design: newDesign);
    _save();
  }

  void addSection(ResumeSection section) {
    if (state == null) return;
    state = state!.copyWith(sections: [...state!.sections, section]);
    _save();
  }

  void removeSection(String sectionId) {
    if (state == null) return;
    state = state!.copyWith(
      sections: state!.sections.where((s) => s.id != sectionId).toList(),
    );
    _save();
  }

  void reorderSection(int oldIndex, int newIndex) {
    if (state == null) return;
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final sections = List<ResumeSection>.from(state!.sections);
    final item = sections.removeAt(oldIndex);
    sections.insert(newIndex, item);
    state = state!.copyWith(sections: sections);
    _save();
  }

  void updateSection(ResumeSection updatedSection) {
    if (state == null) return;
    final index = state!.sections.indexWhere((s) => s.id == updatedSection.id);
    if (index != -1) {
      final sections = List<ResumeSection>.from(state!.sections);
      sections[index] = updatedSection;
      state = state!.copyWith(sections: sections);
      _save();
    }
  }

  Future<void> _save() async {
    // Debounce save or save immediately
    // await _repository.saveProject(state!);
    if (state != null) {
      debugPrint('Resume saved: ${state!.id}');
    }
  }
}
