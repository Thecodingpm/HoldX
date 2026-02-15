class QuizAnswers {
  final String struggleDuration;
  final String relapseFrequency;
  final String triggerSituation;
  final String hardestTime;
  final String sleepQuality;
  final String exerciseFrequency;
  final String supportSystem;
  final String previousAttempts;
  final String mainGoal;
  final int motivationScore;

  QuizAnswers({
    required this.struggleDuration,
    required this.relapseFrequency,
    required this.triggerSituation,
    required this.hardestTime,
    required this.sleepQuality,
    required this.exerciseFrequency,
    required this.supportSystem,
    required this.previousAttempts,
    required this.mainGoal,
    required this.motivationScore,
  });

  /// Calculate estimated recovery days based on all 10 answers
  int calculateRecoveryEstimate() {
    int baseDays = 60;

    // Struggle duration impact
    switch (struggleDuration) {
      case '3+ years':
        baseDays += 35;
      case '1-3 years':
        baseDays += 20;
      case '6–12 months':
        baseDays += 10;
    }

    // Relapse frequency impact
    switch (relapseFrequency) {
      case 'Multiple times a day':
        baseDays += 35;
      case 'Daily':
        baseDays += 25;
      case 'Few times a week':
        baseDays += 12;
    }

    // Trigger situation impact
    switch (triggerSituation) {
      case 'Stress & anxiety':
        baseDays += 15;
      case 'Loneliness':
        baseDays += 12;
      case 'Boredom':
        baseDays += 8;
    }

    // Sleep quality impact
    switch (sleepQuality) {
      case 'Terrible':
        baseDays += 15;
      case 'Poor':
        baseDays += 10;
      case 'Okay':
        baseDays += 5;
    }

    // Exercise bonus (reduces days)
    switch (exerciseFrequency) {
      case 'Daily':
        baseDays -= 15;
      case 'Few times a week':
        baseDays -= 8;
      case 'Rarely':
        baseDays += 5;
      case 'Never':
        baseDays += 10;
    }

    // Support system impact
    switch (supportSystem) {
      case 'Strong support network':
        baseDays -= 15;
      case 'A few people':
        baseDays -= 5;
      case 'No one knows':
        baseDays += 15;
    }

    // Previous attempts impact
    switch (previousAttempts) {
      case 'Lost count':
        baseDays += 20;
      case 'Many times (4+)':
        baseDays += 10;
      case '1-2 times':
        baseDays += 5;
      case 'This is my first try':
        baseDays -= 5;
    }

    // Motivation bonus
    if (motivationScore >= 9) {
      baseDays -= 20;
    } else if (motivationScore >= 7) {
      baseDays -= 10;
    } else if (motivationScore <= 3) {
      baseDays += 15;
    } else if (motivationScore <= 5) {
      baseDays += 5;
    }

    return baseDays.clamp(30, 180);
  }

  /// Get difficulty level
  String getDifficultyLevel() {
    final days = calculateRecoveryEstimate();
    if (days <= 50) return 'Moderate';
    if (days <= 80) return 'Challenging';
    if (days <= 120) return 'Hard';
    return 'Very Hard';
  }

  /// Get personalized recovery message
  String getRecoveryMessage() {
    final days = calculateRecoveryEstimate();
    final weeks = (days / 7).ceil();

    if (days <= 50) {
      return 'Your journey is estimated at around $days days (~$weeks weeks). '
          'With your motivation and habits, you have a strong foundation for recovery.';
    } else if (days <= 80) {
      return 'Your estimated recovery is around $days days (~$weeks weeks). '
          'It will take dedication, but thousands have walked this path successfully.';
    } else if (days <= 120) {
      return 'Your recovery may take around $days days (~$weeks weeks). '
          'This is a deep-rooted habit, but every day of progress rewires your brain.';
    } else {
      return 'Your journey may be around $days days (~$weeks weeks). '
          'This will be challenging, but remember: the brain is incredibly adaptable.';
    }
  }

  /// Get phase descriptions for recovery timeline
  static const phases = [
    {
      'title': 'Days 1–7: Withdrawal',
      'description': 'Strongest urges and cravings. Your brain is adjusting to new dopamine levels.',
      'icon': '🔥',
    },
    {
      'title': 'Days 8–30: Rewiring',
      'description': 'Urges decrease. New neural pathways are forming. Mental clarity improves.',
      'icon': '🧠',
    },
    {
      'title': 'Days 31–90: Building',
      'description': 'Healthy habits solidify. Confidence and self-control grow significantly.',
      'icon': '💪',
    },
    {
      'title': 'Day 90+: Maintenance',
      'description': 'The habit loses its grip. Focus on maintaining your new identity.',
      'icon': '🌳',
    },
  ];

  /// Get personalized tips based on answers
  List<String> getPersonalizedTips() {
    final tips = <String>[];

    // Based on trigger
    switch (triggerSituation) {
      case 'Stress & anxiety':
        tips.add('Practice deep breathing when stressed — 4 seconds in, 7 hold, 8 out');
      case 'Boredom':
        tips.add('Replace idle time with a hobby — exercise, reading, or a creative skill');
      case 'Loneliness':
        tips.add('Reach out to a friend or join an online community when lonely');
      case 'Social media':
        tips.add('Set screen time limits and remove triggering apps or accounts');
      case 'Late at night':
        tips.add('Create a strict nighttime routine — put your phone in another room');
    }

    // Based on sleep
    if (sleepQuality == 'Terrible' || sleepQuality == 'Poor') {
      tips.add('Improve sleep: no screens 1 hour before bed, keep a consistent schedule');
    }

    // Based on exercise
    if (exerciseFrequency == 'Rarely' || exerciseFrequency == 'Never') {
      tips.add('Start with 15-minute walks daily — exercise is a powerful dopamine reset');
    }

    // Based on support
    if (supportSystem == 'No one knows') {
      tips.add('Consider telling one trusted person — accountability dramatically helps');
    }

    // Based on motivation
    if (motivationScore <= 4) {
      tips.add('Write down your "why" and read it every morning — motivation follows action');
    }

    // Based on hardest time
    switch (hardestTime) {
      case 'Night':
        tips.add('Keep your device outside the bedroom at night');
      case 'Morning':
        tips.add('Start mornings with cold water & movement instead of screen time');
      case 'When stressed':
        tips.add('Build a "stress toolkit": journal, call a friend, or go for a walk');
    }

    return tips.take(5).toList();
  }

  /// Factor breakdown — what's helping and hurting
  List<Map<String, dynamic>> getFactorBreakdown() {
    final factors = <Map<String, dynamic>>[];

    // Struggle duration
    final durationDays = switch (struggleDuration) {
      '3+ years' => 35,
      '1-3 years' => 20,
      '6–12 months' => 10,
      _ => 0
    };
    if (durationDays > 0) {
      factors.add({
        'label': 'Habit duration ($struggleDuration)',
        'days': durationDays,
        'positive': false,
      });
    }

    // Relapse frequency
    final relapseDays = switch (relapseFrequency) {
      'Multiple times a day' => 35,
      'Daily' => 25,
      'Few times a week' => 12,
      _ => 0,
    };
    if (relapseDays > 0) {
      factors.add({
        'label': 'Relapse frequency ($relapseFrequency)',
        'days': relapseDays,
        'positive': false,
      });
    }

    // Exercise
    final exerciseDays = switch (exerciseFrequency) {
      'Daily' => -15,
      'Few times a week' => -8,
      _ => 0,
    };
    if (exerciseDays < 0) {
      factors.add({
        'label': 'Exercise ($exerciseFrequency)',
        'days': exerciseDays.abs(),
        'positive': true,
      });
    }

    // Support
    final supportDays = switch (supportSystem) {
      'Strong support network' => -15,
      'A few people' => -5,
      _ => 0,
    };
    if (supportDays < 0) {
      factors.add({
        'label': 'Support system',
        'days': supportDays.abs(),
        'positive': true,
      });
    }

    // Motivation
    if (motivationScore >= 7) {
      factors.add({
        'label': 'High motivation ($motivationScore/10)',
        'days': motivationScore >= 9 ? 20 : 10,
        'positive': true,
      });
    } else if (motivationScore <= 3) {
      factors.add({
        'label': 'Low motivation ($motivationScore/10)',
        'days': 15,
        'positive': false,
      });
    }

    return factors;
  }

  Map<String, dynamic> toJson() => {
    'struggle_duration': struggleDuration,
    'relapse_frequency': relapseFrequency,
    'trigger_situation': triggerSituation,
    'hardest_time': hardestTime,
    'sleep_quality': sleepQuality,
    'exercise_frequency': exerciseFrequency,
    'support_system': supportSystem,
    'previous_attempts': previousAttempts,
    'main_goal': mainGoal,
    'motivation_score': motivationScore,
  };

  factory QuizAnswers.fromJson(Map<String, dynamic> json) => QuizAnswers(
    struggleDuration: json['struggle_duration'],
    relapseFrequency: json['relapse_frequency'],
    triggerSituation: json['trigger_situation'] ?? '',
    hardestTime: json['hardest_time'],
    sleepQuality: json['sleep_quality'] ?? '',
    exerciseFrequency: json['exercise_frequency'] ?? '',
    supportSystem: json['support_system'] ?? '',
    previousAttempts: json['previous_attempts'] ?? '',
    mainGoal: json['main_goal'],
    motivationScore: json['motivation_score'],
  );
}
