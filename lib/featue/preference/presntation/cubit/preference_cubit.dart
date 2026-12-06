import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus_flow/core/services/local/local_helper.dart';
import 'package:focus_flow/featue/preference/presntation/cubit/preference_state.dart';

class PreferenceCubit extends Cubit<PreferenceState> {
  static const int totalPages = 5;

  PreferenceCubit() : super(const PreferenceState());

  void toggleOption({
    required int questionId,
    required String option,
    required bool isMultiSelect,
  }) {
    final updated = Map<int, Set<String>>.from(
      state.selectedAnswers.map((k, v) => MapEntry(k, Set<String>.from(v))),
    );

    final currentSet = Set<String>.from(updated[questionId] ?? <String>{});

    if (currentSet.contains(option)) {
      currentSet.remove(option);
    } else {
      currentSet.add(option);
    }
    updated[questionId] = currentSet;

    emit(state.copyWith(selectedAnswers: updated));
  }

  void nextPage() {
    if (state.currentPage < totalPages - 1) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
    }
  }

  void previousPage() {
    if (state.currentPage > 0) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
    }
  }

  Future<void> savePreferences() async {
    final serializable = state.selectedAnswers.map(
      (key, value) => MapEntry(key.toString(), value.toList()),
    );
    await LocalHelper.setString('user_preferences', jsonEncode(serializable));
  }
}
