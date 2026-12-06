class PreferenceState {
  final int currentPage;
  final Map<int, Set<String>> selectedAnswers;

  const PreferenceState({
    this.currentPage = 0,
    this.selectedAnswers = const {},
  });

  PreferenceState copyWith({
    int? currentPage,
    Map<int, Set<String>>? selectedAnswers,
  }) {
    return PreferenceState(
      currentPage: currentPage ?? this.currentPage,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
    );
  }
}
