class UrgeEvent {
  final String id;
  final DateTime timestamp;
  final String copingStrategy; // 'breathing', 'walk', 'cold_shower', 'workout', etc.
  final bool completed;
  final String? triggerCategory;
  
  UrgeEvent({
    required this.id,
    required this.timestamp,
    required this.copingStrategy,
    required this.completed,
    this.triggerCategory,
  });
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'coping_strategy': copingStrategy,
    'completed': completed ? 1 : 0,
    'trigger_category': triggerCategory,
  };
  
  factory UrgeEvent.fromJson(Map<String, dynamic> json) => UrgeEvent(
    id: json['id'],
    timestamp: DateTime.parse(json['timestamp']),
    copingStrategy: json['coping_strategy'],
    completed: json['completed'] == 1,
    triggerCategory: json['trigger_category'],
  );
}
