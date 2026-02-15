class BlockAttempt {
  final String id;
  final String websiteId;
  final String url;
  final DateTime timestamp;
  final bool unlocked;
  final String? emotionTag; // 'bored', 'stressed', 'anxious', 'lonely'
  final int? unlockDurationMinutes;

  BlockAttempt({
    required this.id,
    required this.websiteId,
    required this.url,
    required this.timestamp,
    this.unlocked = false,
    this.emotionTag,
    this.unlockDurationMinutes,
  });

  factory BlockAttempt.fromMap(Map<String, dynamic> map) {
    return BlockAttempt(
      id: map['id'] as String,
      websiteId: map['website_id'] as String,
      url: map['url'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      unlocked: (map['unlocked'] as int) == 1,
      emotionTag: map['emotion_tag'] as String?,
      unlockDurationMinutes: map['unlock_duration_minutes'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'website_id': websiteId,
      'url': url,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'unlocked': unlocked ? 1 : 0,
      'emotion_tag': emotionTag,
      'unlock_duration_minutes': unlockDurationMinutes,
    };
  }

  BlockAttempt copyWith({
    String? id,
    String? websiteId,
    String? url,
    DateTime? timestamp,
    bool? unlocked,
    String? emotionTag,
    int? unlockDurationMinutes,
  }) {
    return BlockAttempt(
      id: id ?? this.id,
      websiteId: websiteId ?? this.websiteId,
      url: url ?? this.url,
      timestamp: timestamp ?? this.timestamp,
      unlocked: unlocked ?? this.unlocked,
      emotionTag: emotionTag ?? this.emotionTag,
      unlockDurationMinutes: unlockDurationMinutes ?? this.unlockDurationMinutes,
    );
  }
}
