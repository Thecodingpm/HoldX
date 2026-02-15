class DailyCheckIn {
  final String id;
  final DateTime date;
  final int moodRating; // 1-5 (1=great, 5=very hard)
  final String dayStatus; // 'clean', 'close_call', 'relapsed'
  final String? note;
  
  DailyCheckIn({
    required this.id,
    required this.date,
    required this.moodRating,
    required this.dayStatus,
    this.note,
  });
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'mood_rating': moodRating,
    'day_status': dayStatus,
    'note': note,
  };
  
  factory DailyCheckIn.fromJson(Map<String, dynamic> json) => DailyCheckIn(
    id: json['id'],
    date: DateTime.parse(json['date']),
    moodRating: json['mood_rating'],
    dayStatus: json['day_status'],
    note: json['note'],
  );
}
