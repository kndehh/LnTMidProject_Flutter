class StepEntry {
  final DateTime date;
  int steps;

  StepEntry({required this.date, required this.steps});

  String get category {
    if (steps < 4000) return 'Bad';
    if (steps <= 8000) return 'Average';
    return 'Good';
  }
}
