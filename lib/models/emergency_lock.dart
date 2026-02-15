/// Model for Emergency Lock
/// Prevents bypassing blocks for specified duration
class EmergencyLock {
  final String id;
  final List<String> websiteIds;
  final DateTime startTime;
  final int durationMinutes;
  final bool isActive;

  EmergencyLock({
    required this.id,
    required this.websiteIds,
    required this.startTime,
    required this.durationMinutes,
    this.isActive = true,
  });

  /// Check if lock is still in effect
  bool get isExpired {
    final endTime = startTime.add(Duration(minutes: durationMinutes));
    return DateTime.now().isAfter(endTime);
  }

  /// Get remaining minutes
  int get remainingMinutes {
    if (isExpired) return 0;
    final endTime = startTime.add(Duration(minutes: durationMinutes));
    return endTime.difference(DateTime.now()).inMinutes;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'websiteIds': websiteIds.join(','),
      'startTime': startTime.toIso8601String(),
      'durationMinutes': durationMinutes,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory EmergencyLock.fromMap(Map<String, dynamic> map) {
    return EmergencyLock(
      id: map['id'] as String,
      websiteIds: (map['websiteIds'] as String).split(','),
      startTime: DateTime.parse(map['startTime'] as String),
      durationMinutes: map['durationMinutes'] as int,
      isActive: map['isActive'] == 1,
    );
  }
}
