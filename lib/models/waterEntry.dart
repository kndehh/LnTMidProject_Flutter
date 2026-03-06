class WaterEntry {
  final DateTime date;
  double liters;

  WaterEntry({required this.date, required this.liters});

  String get category {
    if (liters < 1.5) return 'Bad';
    if (liters <= 2.0) return 'Average';
    return 'Good';
  }
}
