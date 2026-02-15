class UserProfile {
  final String id;
  
  // Original fields
  final String goal; // 'quit_completely', 'reduce_significantly', 'reduce_moderately', 'build_awareness', 'support_someone'
  final String journeyDuration; // 'less_6_months', '6_to_12_months', '1_to_3_years', '3_to_5_years', 'over_5_years'
  final List<String> triggers; // Original single trigger list (kept for backwards compatibility)
  final bool previousAttempts;
  final String checkInTime; // '08:00'
  final DateTime createdAt;
  
  // Smart onboarding fields
  final String? archetype; // 'night_owl_stressed', 'boredom_surfer', 'social_anxiety_coper', etc.
  final int? attemptCount; // 'first_time', '2_to_3_times', '4_to_10_times', 'over_10_times', 'lost_count' mapped to numbers
  final String? longestStreak; // 'never_tried', 'few_days', '1_to_4_weeks', '1_to_3_months', '3_to_6_months', 'over_6_months'
  final List<String>? timeTriggers; // ['late_night', 'early_morning', 'afternoon', 'weekends', 'after_work', 'before_bed']
  final List<String>? emotionalTriggers; // ['stress_anxiety', 'boredom', 'loneliness', 'relationship_issues', etc.]
  final List<String>? locationTriggers; // ['bedroom', 'bathroom', 'home_alone', 'work_bathroom', etc.]
  final String? mentalHealth; // 'great', 'okay', 'struggling', 'very_difficult', 'prefer_not_say'
  final String? supportLevel; // 'strong_support', 'some_support', 'one_person', 'no_one_knows', 'isolated'
  final String? biggestFear; // 'withdrawal', 'boredom', 'identity', 'failure_again', 'forever', 'no_fear'
  final String? checkInStyle; // 'daily_detailed', 'daily_quick', 'every_other_day', 'weekly_only', 'manual_only'
  
  // Quiz onboarding fields
  final String? struggleDuration; // 'Less than 6 months', '6–12 months', '1-3 years', '3+ years'
  final String? relapseFrequency; // 'Daily', 'Few times a week', 'Weekly', 'Rarely'
  final String? hardestTime; // 'Morning', 'Night', 'When stressed', 'Random urges'
  final String? mainGoal; // 'Reduce gradually', 'Quit completely', 'Build self-control', 'Improve mental focus'
  final int? motivationScore; // 1-10
  final int? estimatedRecoveryDays; // Calculated recovery timeline
  
  // Timer/counter fields
  final DateTime? timerStartDate; // When current streak started
  
  UserProfile({
    required this.id,
    required this.goal,
    required this.journeyDuration,
    required this.triggers,
    required this.previousAttempts,
    required this.checkInTime,
    required this.createdAt,
    this.archetype,
    this.attemptCount,
    this.longestStreak,
    this.timeTriggers,
    this.emotionalTriggers,
    this.locationTriggers,
    this.mentalHealth,
    this.supportLevel,
    this.biggestFear,
    this.checkInStyle,
    this.timerStartDate,
    this.struggleDuration,
    this.relapseFrequency,
    this.hardestTime,
    this.mainGoal,
    this.motivationScore,
    this.estimatedRecoveryDays,
  });
  
  // Calculate current days from timer start date
  int get currentDays {
    if (timerStartDate == null) return 0;
    return DateTime.now().difference(timerStartDate!).inDays;
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'goal': goal,
    'journey_duration': journeyDuration,
    'triggers': triggers.join(','),
    'previous_attempts': previousAttempts ? 1 : 0,
    'check_in_time': checkInTime,
    'created_at': createdAt.toIso8601String(),
    'archetype': archetype,
    'attempt_count': attemptCount,
    'longest_streak': longestStreak,
    'time_triggers': timeTriggers?.join(','),
    'emotional_triggers': emotionalTriggers?.join(','),
    'location_triggers': locationTriggers?.join(','),
    'mental_health': mentalHealth,
    'support_level': supportLevel,
    'biggest_fear': biggestFear,
    'check_in_style': checkInStyle,
    'timer_start_date': timerStartDate?.toIso8601String(),
    'struggle_duration': struggleDuration,
    'relapse_frequency': relapseFrequency,
    'hardest_time': hardestTime,
    'main_goal': mainGoal,
    'motivation_score': motivationScore,
    'estimated_recovery_days': estimatedRecoveryDays,
  };
  
  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'],
    goal: json['goal'],
    journeyDuration: json['journey_duration'],
    triggers: (json['triggers'] as String).split(',').where((t) => t.isNotEmpty).toList(),
    previousAttempts: json['previous_attempts'] == 1,
    checkInTime: json['check_in_time'],
    createdAt: DateTime.parse(json['created_at']),
    archetype: json['archetype'],
    attemptCount: json['attempt_count'],
    longestStreak: json['longest_streak'],
    timeTriggers: json['time_triggers'] != null 
        ? (json['time_triggers'] as String).split(',').where((t) => t.isNotEmpty).toList() 
        : null,
    emotionalTriggers: json['emotional_triggers'] != null 
        ? (json['emotional_triggers'] as String).split(',').where((t) => t.isNotEmpty).toList() 
        : null,
    locationTriggers: json['location_triggers'] != null 
        ? (json['location_triggers'] as String).split(',').where((t) => t.isNotEmpty).toList() 
        : null,
    mentalHealth: json['mental_health'],
    supportLevel: json['support_level'],
    biggestFear: json['biggest_fear'],
    checkInStyle: json['check_in_style'],
    timerStartDate: json['timer_start_date'] != null 
        ? DateTime.parse(json['timer_start_date']) 
        : null,
    struggleDuration: json['struggle_duration'],
    relapseFrequency: json['relapse_frequency'],
    hardestTime: json['hardest_time'],
    mainGoal: json['main_goal'],
    motivationScore: json['motivation_score'],
    estimatedRecoveryDays: json['estimated_recovery_days'],
  );
}
