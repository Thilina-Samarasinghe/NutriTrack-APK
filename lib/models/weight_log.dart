class WeightLog {
  final String id;
  final String userId;
  final DateTime date;
  final double weight;

  WeightLog({
    required this.id,
    required this.userId,
    required this.date,
    required this.weight,
  });

  factory WeightLog.fromJson(Map<String, dynamic> json) {
    return WeightLog(
      id: json['id'].toString(),
      userId: json['user_id'] as String,
      date: DateTime.parse(json['date'] as String),
      weight: (json['weight'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0],
      'weight': weight,
    };
  }
}
