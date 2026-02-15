class Streak {
  final String id;
  final DateTime startDate;
  final int currentDays;
  final int longestDays;
  final int totalCleanDays;
  final bool isActive;
  
  Streak({
    required this.id,
    required this.startDate,
    required this.currentDays,
    required this.longestDays,
    required this.totalCleanDays,
    this.isActive = true,
  });
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'start_date': startDate.toIso8601String(),
    'current_days': currentDays,
    'longest_days': longestDays,
    'total_clean_days': totalCleanDays,
    'is_active': isActive ? 1 : 0,
  };
  
  factory Streak.fromJson(Map<String, dynamic> json) => Streak(
    id: json['id'],
    startDate: DateTime.parse(json['start_date']),
    currentDays: json['current_days'],
    longestDays: json['longest_days'],
    totalCleanDays: json['total_clean_days'],
    isActive: json['is_active'] == 1,
  );
  
  Streak copyWith({
    String? id,
    DateTime? startDate,
    int? currentDays,
    int? longestDays,
    int? totalCleanDays,
    bool? isActive,
  }) {
    return Streak(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      currentDays: currentDays ?? this.currentDays,
      longestDays: longestDays ?? this.longestDays,
      totalCleanDays: totalCleanDays ?? this.totalCleanDays,
      isActive: isActive ?? this.isActive,
    );
  }
}
