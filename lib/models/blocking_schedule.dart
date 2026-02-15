class BlockingSchedule {
  final String id;
  final String websiteId;
  final ScheduleType scheduleType;
  final List<int>? daysOfWeek; // 1=Monday, 7=Sunday
  final String? startTime; // "09:00"
  final String? endTime; // "17:00"
  final bool enabled;

  BlockingSchedule({
    required this.id,
    required this.websiteId,
    required this.scheduleType,
    this.daysOfWeek,
    this.startTime,
    this.endTime,
    this.enabled = true,
  });

  factory BlockingSchedule.fromMap(Map<String, dynamic> map) {
    return BlockingSchedule(
      id: map['id'] as String,
      websiteId: map['website_id'] as String,
      scheduleType: ScheduleType.values.firstWhere(
        (e) => e.name == map['schedule_type'],
        orElse: () => ScheduleType.always,
      ),
      daysOfWeek: map['days_of_week'] != null
          ? (map['days_of_week'] as String)
              .split(',')
              .map((e) => int.parse(e))
              .toList()
          : null,
      startTime: map['start_time'] as String?,
      endTime: map['end_time'] as String?,
      enabled: (map['enabled'] as int?) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'website_id': websiteId,
      'schedule_type': scheduleType.name,
      'days_of_week': daysOfWeek?.join(','),
      'start_time': startTime,
      'end_time': endTime,
      'enabled': enabled ? 1 : 0,
    };
  }

  /// Check if blocking is active right now based on this schedule
  bool isActiveNow() {
    if (!enabled) return false;

    final now = DateTime.now();

    switch (scheduleType) {
      case ScheduleType.always:
        return true;

      case ScheduleType.workHours:
        // Monday-Friday, 9am-5pm
        if (now.weekday > 5) return false; // Weekend
        return _isWithinTimeRange(now, '09:00', '17:00');

      case ScheduleType.sleepTime:
        // 10pm-7am daily
        return _isWithinTimeRange(now, '22:00', '07:00');

      case ScheduleType.weekends:
        // Saturday-Sunday all day
        return now.weekday >= 6;

      case ScheduleType.custom:
        // Check custom days and time
        if (daysOfWeek != null && !daysOfWeek!.contains(now.weekday)) {
          return false;
        }
        if (startTime != null && endTime != null) {
          return _isWithinTimeRange(now, startTime!, endTime!);
        }
        return true;
    }
  }

  bool _isWithinTimeRange(DateTime now, String start, String end) {
    final startParts = start.split(':');
    final endParts = end.split(':');

    final startHour = int.parse(startParts[0]);
    final startMinute = int.parse(startParts[1]);
    final endHour = int.parse(endParts[0]);
    final endMinute = int.parse(endParts[1]);

    final nowMinutes = now.hour * 60 + now.minute;
    final startMinutes = startHour * 60 + startMinute;
    final endMinutes = endHour * 60 + endMinute;

    // Handle overnight ranges (e.g., 22:00-07:00)
    if (endMinutes < startMinutes) {
      return nowMinutes >= startMinutes || nowMinutes <= endMinutes;
    }

    return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
  }
}

enum ScheduleType {
  always,
  workHours,
  sleepTime,
  weekends,
  custom,
}
