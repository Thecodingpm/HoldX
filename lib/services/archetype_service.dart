/// Service for detecting user archetypes based on onboarding quiz responses
class ArchetypeService {
  /// Detects user archetype from quiz answers
  /// Returns one of: 'night_owl_stressed', 'boredom_surfer', 'social_anxiety_coper', 
  /// 'routine_rebel', 'emotional_coper', 'weekend_warrior', or 'hybrid'
  static String detectArchetype(Map<String, dynamic> answers) {
    final List<String> timeTriggers = answers['timeTriggers'] ?? [];
    final List<String> emotionalTriggers = answers['emotionalTriggers'] ?? [];
    final String mentalHealth = answers['mentalHealth'] ?? '';
    
    // Night Owl Stressed: late_night + stress/insomnia
    if (timeTriggers.contains('late_night') || timeTriggers.contains('before_bed')) {
      if (emotionalTriggers.contains('stress_anxiety') || emotionalTriggers.contains('insomnia')) {
        return 'night_owl_stressed';
      }
    }
    
    // Boredom Surfer: boredom + social_media + afternoon/weekends
    if (emotionalTriggers.contains('boredom')) {
      if (emotionalTriggers.contains('social_media') || 
          timeTriggers.contains('weekends') || 
          timeTriggers.contains('afternoon')) {
        return 'boredom_surfer';
      }
    }
    
    // Social Anxiety Coper: loneliness + relationship_issues
    if (emotionalTriggers.contains('loneliness') || 
        emotionalTriggers.contains('relationship_issues')) {
      return 'social_anxiety_coper';
    }
    
    // Routine Rebel: routine_disruption
    if (emotionalTriggers.contains('routine_disruption')) {
      return 'routine_rebel';
    }
    
    // Emotional Coper: stress + multiple emotional triggers
    if (emotionalTriggers.contains('stress_anxiety') && 
        (emotionalTriggers.contains('failure_stress') || 
         emotionalTriggers.contains('success_celebration'))) {
      return 'emotional_coper';
    }
    
    // Weekend Warrior: weekends as primary time trigger
    if (timeTriggers.contains('weekends') && timeTriggers.length <= 2) {
      return 'weekend_warrior';
    }
    
    // Default: Hybrid (blend of patterns)
    return 'hybrid';
  }
  
  /// Get archetype-specific configuration
  static Map<String, dynamic> getArchetypeConfig(String archetype) {
    switch (archetype) {
      case 'night_owl_stressed':
        return {
          'name': 'Night Owl Stressed',
          'description': 'Late-night urges driven by stress and sleep issues',
          'notification_times': ['21:00', '22:30'], // 9 PM prevention, 10:30 PM curfew
          'difficulty': 6, // Medium
          'daily_tasks': [
            'Evening meditation (10 min)',
            'Journal 3 gratitude items before bed',
            'Read fiction for 20 min instead',
          ],
          'ai_tone': 'gentle_parent',
          'focus_areas': ['sleep_hygiene', 'stress_management'],
        };
        
      case 'boredom_surfer':
        return {
          'name': 'Boredom Surfer',
          'description': 'Idle browsing that escalates when bored',
          'notification_times': ['14:00', '20:00'], // Afternoon & evening
          'difficulty': 4, // Low - needs redirection not restriction
          'daily_tasks': [
            'Find 3 new hobbies this week',
            'Set up weekend plans by Friday',
            'Join one online community',
          ],
          'ai_tone': 'enthusiastic_coach',
          'focus_areas': ['hobby_building', 'social_activities'],
        };
        
      case 'social_anxiety_coper':
        return {
          'name': 'Social Anxiety Coper',
          'description': 'Using as emotional void-filler for loneliness',
          'notification_times': ['10:00', '18:00'], // Morning & evening connection prompts
          'difficulty': 7, // High empathy, compassionate
          'daily_tasks': [
            'Call or text someone you care about',
            'Journal: What made you feel connected?',
            'Self-compassion exercise',
          ],
          'ai_tone': 'therapist',
          'focus_areas': ['connection', 'self_compassion', 'therapy_resources'],
        };
        
      case 'routine_rebel':
        return {
          'name': 'Routine Rebel',
          'description': 'Relapses during life changes and disruptions',
          'notification_times': ['09:00', '20:00'], // Morning routine check
          'difficulty': 6, // Adaptive
          'daily_tasks': [
            'Build one micro-habit today',
            'What\'s one thing you can control right now?',
          ],
          'ai_tone': 'realist',
          'focus_areas': ['routine_building', 'flexibility'],
        };
        
      case 'emotional_coper':
        return {
          'name': 'Emotional Coper',
          'description': 'Any strong emotion triggers urges',
          'notification_times': ['10:00', '18:00'], // Emotion check-ins
          'difficulty': 6, // Medium, emotion regulation focus
          'daily_tasks': [
            'Name 3 emotions you felt today',
            'Healthy emotion release: write, run, or clean',
            'Opposite action: if sad, do something active',
          ],
          'ai_tone': 'dbt_therapist',
          'focus_areas': ['emotion_regulation', 'mindfulness'],
        };
        
      case 'weekend_warrior':
        return {
          'name': 'Weekend Warrior',
          'description': 'Clean Mon-Fri, struggles Sat-Sun',
          'notification_times': ['18:00'], // Friday evening + weekend check-ins
          'weekend_notifications': ['10:00', '18:00'], // Saturday & Sunday
          'difficulty': 7, // Weekend-specific escalation
          'daily_tasks': [
            'Thursday: Schedule 2 weekend activities',
            'Saturday: Morning self-improvement hour',
          ],
          'ai_tone': 'accountability_buddy',
          'focus_areas': ['weekend_planning', 'structure'],
        };
        
      default: // hybrid
        return {
          'name': 'Hybrid Pattern',
          'description': 'Multiple trigger patterns',
          'notification_times': ['12:00', '20:00'],
          'difficulty': 5,
          'daily_tasks': [
            'Daily check-in',
            'One healthy coping activity',
          ],
          'ai_tone': 'supportive',
          'focus_areas': ['general_support'],
        };
    }
  }
}
