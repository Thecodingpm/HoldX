import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/app_state.dart';
import '../../services/archetype_service.dart';
import '../../models/user_profile.dart';
import '../../utils/haptic_helper.dart';
import '../main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  // Q1: Primary goal
  String? _goal;
  
  // Q2: Duration of struggle
  String? _journeyDuration;
  
  // Q3: Previous attempts
  String? _attemptCount;
  
  // Q4: Longest streak
  String? _longestStreak;
  
  // Q5: Time triggers (multi-select, up to 3)
  List<String> _timeTriggers = [];
  
  // Q6: Emotional triggers (multi-select, up to 4)
  List<String> _emotionalTriggers = [];
  
  // Q7: Location triggers (multi-select)
  List<String> _locationTriggers = [];
  
  // Q8: Mental health status
  String? _mentalHealth;
  
  // Q9: Support system
  String? _supportLevel;
  
  // Q10: Biggest fear
  String? _biggestFear;
  
  // Q11: Check-in style
  String? _checkInStyle;
  
  // Q12: Check-in time
  TimeOfDay _checkInTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 11) {  // 12 pages (0-11)
      HapticHelper.light();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    // Detect archetype
    final archetype = ArchetypeService.detectArchetype({
      'timeTriggers': _timeTriggers,
      'emotionalTriggers': _emotionalTriggers,
      'mentalHealth': _mentalHealth,
    });

    final profile = UserProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      goal: _goal!,
      journeyDuration: _journeyDuration!,
      triggers: [..._emotionalTriggers], // Backwards compatibility
      previousAttempts: _attemptCount != 'first_time',
      checkInTime: '${_checkInTime.hour.toString().padLeft(2, '0')}:${_checkInTime.minute.toString().padLeft(2, '0')}',
      createdAt: DateTime.now(),
      archetype: archetype,
      attemptCount: _mapAttemptCount(_attemptCount),
      longestStreak: _longestStreak,
      timeTriggers: _timeTriggers,
      emotionalTriggers: _emotionalTriggers,
      locationTriggers: _locationTriggers,
      mentalHealth: _mentalHealth,
      supportLevel: _supportLevel,
      biggestFear: _biggestFear,
      checkInStyle: _checkInStyle,
      timerStartDate: DateTime.now(), // Start timer
    );

    HapticHelper.heavy();
    
    try {
      await context.read<AppState>().saveOnboardingData(profile);
    } catch (e) {
      debugPrint('Error saving onboarding data: $e');
    }

    // Persist quiz completion
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('quiz_completed', true);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  int? _mapAttemptCount(String? attempt) {
    switch (attempt) {
      case 'first_time': return 0;
      case '2_to_3_times': return 2;
      case '4_to_10_times': return 7;
      case 'over_10_times': return 12;
      case 'lost_count': return 20;
      default: return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _currentPage > 0
            ? IconButton(
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () {
                  HapticHelper.light();
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              )
            : null,
        title: Text('${_currentPage + 1}/12'),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentPage + 1) / 12,
            backgroundColor: const Color(0xFF2A2A32),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF8B7FF4)),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (page) {
                setState(() {
                  _currentPage = page;
                });
              },
              children: [
                _buildGoalPage(),
                _buildDurationPage(),
                _buildAttemptsPage(),
                _buildLongestStreakPage(),
                _buildTimeTriggersPage(),
                _buildEmotionalTriggersPage(),
                _buildLocationTriggersPage(),
                _buildMentalHealthPage(),
                _buildSupportPage(),
                _buildFearPage(),
                _buildCheckInStylePage(),
                _buildCheckInTimePage(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Q1: Primary Goal
  Widget _buildGoalPage() {
    return _QuizPage(
      question: "What's your primary goal?",
      options: const [
        _QuizOption(
          value: 'quit_completely',
          label: 'Quit completely forever',
          icon: LucideIcons.shield,
        ),
        _QuizOption(
          value: 'reduce_significantly',
          label: 'Reduce to once per week or less',
          icon: LucideIcons.trendingDown,
        ),
        _QuizOption(
          value: 'reduce_moderately',
          label: 'Cut down but not eliminate',
          icon: LucideIcons.barChart2,
        ),
        _QuizOption(
          value: 'build_awareness',
          label: 'Track and understand my patterns',
          icon: LucideIcons.brain,
        ),
      ],
      selectedValue: _goal,
      onSelected: (value) {
        setState(() => _goal = value);
      },
      onContinue: _nextPage,
    );
  }

  // Q2: Duration
  Widget _buildDurationPage() {
    return _QuizPage(
      question: "How long have you struggled with this?",
      options: const [
        _QuizOption(value: 'less_6_months', label: 'Less than 6 months', icon: LucideIcons.calendar),
        _QuizOption(value: '6_to_12_months', label: '6 months to 1 year', icon: LucideIcons.calendar),
        _QuizOption(value: '1_to_3_years', label: '1-3 years', icon: LucideIcons.calendar),
        _QuizOption(value: '3_to_5_years', label: '3-5 years', icon: LucideIcons.calendar),
        _QuizOption(value: 'over_5_years', label: 'More than 5 years', icon: LucideIcons.calendar),
      ],
      selectedValue: _journeyDuration,
      onSelected: (value) {
        setState(() => _journeyDuration = value);
      },
      onContinue: _nextPage,
    );
  }

  // Q3: Attempts
  Widget _buildAttemptsPage() {
    return _QuizPage(
      question: "How many times have you tried to quit before?",
      options: const [
        _QuizOption(value: 'first_time', label: 'This is my first attempt', icon: LucideIcons.sparkles),
        _QuizOption(value: '2_to_3_times', label: '2-3 times', icon: LucideIcons.repeat),
        _QuizOption(value: '4_to_10_times', label: '4-10 times', icon: LucideIcons.repeat),
        _QuizOption(value: 'over_10_times', label: 'More than 10 times', icon: LucideIcons.repeat),
        _QuizOption(value: 'lost_count', label: "I've lost count", icon: LucideIcons.infinity),
      ],
      selectedValue: _attemptCount,
      onSelected: (value) {
        setState(() => _attemptCount = value);
      },
      onContinue: _nextPage,
    );
  }

  // Q4: Longest Streak
  Widget _buildLongestStreakPage() {
    return _QuizPage(
      question: "What's your longest streak ever?",
      options: const [
        _QuizOption(value: 'never_tried', label: 'Never tracked before', icon: LucideIcons.helpCircle),
        _QuizOption(value: 'few_days', label: 'A few days (1-6 days)', icon: LucideIcons.calendar),
        _QuizOption(value: '1_to_4_weeks', label: '1-4 weeks', icon: LucideIcons.calendar),
        _QuizOption(value: '1_to_3_months', label: '1-3 months', icon: LucideIcons.calendar),
        _QuizOption(value: '3_to_6_months', label: '3-6 months', icon: LucideIcons.trophy),
        _QuizOption(value: 'over_6_months', label: 'Over 6 months', icon: LucideIcons.award),
      ],
      selectedValue: _longestStreak,
      onSelected: (value) {
        setState(() => _longestStreak = value);
      },
      onContinue: _nextPage,
    );
  }

  // Q5: Time Triggers (Multi-select, up to 3)
  Widget _buildTimeTriggersPage() {
    return _MultiSelectQuizPage(
      question: "When do urges hit hardest?",
      subtitle: "Select up to 3",
      maxSelections: 3,
      options: const [
        _QuizOption(value: 'late_night', label: 'Late night (10 PM - 2 AM)', icon: LucideIcons.moon),
        _QuizOption(value: 'early_morning', label: 'Early morning (5 AM - 8 AM)', icon: LucideIcons.sunrise),
        _QuizOption(value: 'afternoon', label: 'Afternoon (2 PM - 6 PM)', icon: LucideIcons.sun),
        _QuizOption(value: 'weekends', label: 'Weekends specifically', icon: LucideIcons.calendar),
        _QuizOption(value: 'after_work', label: 'Right after work/school', icon: LucideIcons.briefcase),
        _QuizOption(value: 'before_bed', label: 'Before bed routine', icon: LucideIcons.bed),
        _QuizOption(value: 'no_pattern', label: 'No specific pattern', icon: LucideIcons.shuffle),
      ],
      selectedValues: _timeTriggers,
      onChanged: (values) {
        setState(() => _timeTriggers = values);
      },
      onContinue: _nextPage,
    );
  }

  // Q6: Emotional Triggers (Multi-select, up to 4)
  Widget _buildEmotionalTriggersPage() {
    return _MultiSelectQuizPage(
      question: "What triggers you most?",
      subtitle: "Select up to 4",
      maxSelections: 4,
      options: const [
        _QuizOption(value: 'stress_anxiety', label: 'Stress or anxiety', icon: LucideIcons.frown),
        _QuizOption(value: 'boredom', label: 'Boredom or nothing to do', icon: LucideIcons.coffee),
        _QuizOption(value: 'loneliness', label: 'Loneliness or feeling disconnected', icon: LucideIcons.userMinus),
        _QuizOption(value: 'relationship_issues', label: 'Relationship problems', icon: LucideIcons.heartCrack),
        _QuizOption(value: 'social_media', label: 'Social media / scrolling', icon: LucideIcons.smartphone),
        _QuizOption(value: 'specific_websites', label: 'Specific websites or apps', icon: LucideIcons.globe),
        _QuizOption(value: 'insomnia', label: "Can't sleep / lying in bed", icon: LucideIcons.moonStar),
        _QuizOption(value: 'success_celebration', label: 'After achievements (reward-seeking)', icon: LucideIcons.partyPopper),
        _QuizOption(value: 'failure_stress', label: 'After failures or bad news', icon: LucideIcons.cloudRain),
        _QuizOption(value: 'routine_disruption', label: 'When routines get disrupted', icon: LucideIcons.shuffle),
      ],
      selectedValues: _emotionalTriggers,
      onChanged: (values) {
        setState(() => _emotionalTriggers = values);
      },
      onContinue: _nextPage,
    );
  }

  // Q7: Location Triggers (Multi-select)
  Widget _buildLocationTriggersPage() {
    return _MultiSelectQuizPage(
      question: "Where does it usually happen?",
      subtitle: "Select all that apply",
      maxSelections: 10,
      options: const [
        _QuizOption(value: 'bedroom', label: 'Bedroom', icon: LucideIcons.bed),
        _QuizOption(value: 'bathroom', label: 'Bathroom', icon: LucideIcons.droplet),
        _QuizOption(value: 'home_alone', label: 'Home when alone', icon: LucideIcons.home),
        _QuizOption(value: 'work_bathroom', label: 'Work/school bathroom', icon: LucideIcons.briefcase),
        _QuizOption(value: 'public_places', label: 'Public places (surprisingly)', icon: LucideIcons.mapPin),
        _QuizOption(value: 'anywhere', label: 'Anywhere with privacy', icon: LucideIcons.globe),
      ],
      selectedValues: _locationTriggers,
      onChanged: (values) {
        setState(() => _locationTriggers = values);
      },
      onContinue: _nextPage,
    );
  }

  // Q8: Mental Health
  Widget _buildMentalHealthPage() {
    return _QuizPage(
      question: "How would you describe your current mental health?",
      options: const [
        _QuizOption(value: 'great', label: "Great - I'm in a good place", icon: LucideIcons.smile),
        _QuizOption(value: 'okay', label: 'Okay - some ups and downs', icon: LucideIcons.meh),
        _QuizOption(value: 'struggling', label: 'Struggling - this is part of bigger issues', icon: LucideIcons.frown),
        _QuizOption(value: 'very_difficult', label: 'Very difficult - I need professional help', icon: LucideIcons.cloudRain),
        _QuizOption(value: 'prefer_not_say', label: 'Prefer not to say', icon: LucideIcons.lock),
      ],
      selectedValue: _mentalHealth,
      onSelected: (value) {
        setState(() => _mentalHealth = value);
      },
      onContinue: _nextPage,
    );
  }

  // Q9: Support System
  Widget _buildSupportPage() {
    return _QuizPage(
      question: "Do you have support in real life?",
      options: const [
        _QuizOption(value: 'strong_support', label: 'Yes, strong support system', icon: LucideIcons.users),
        _QuizOption(value: 'some_support', label: 'Some people know', icon: LucideIcons.userPlus),
        _QuizOption(value: 'one_person', label: 'Only one person knows', icon: LucideIcons.user),
        _QuizOption(value: 'no_one_knows', label: 'No one knows about this', icon: LucideIcons.userMinus),
        _QuizOption(value: 'isolated', label: 'I feel very isolated', icon: LucideIcons.cloudRain),
      ],
      selectedValue: _supportLevel,
      onSelected: (value) {
        setState(() => _supportLevel = value);
      },
      onContinue: _nextPage,
    );
  }

  // Q10: Biggest Fear
  Widget _buildFearPage() {
    return _QuizPage(
      question: "What's your biggest fear about quitting?",
      options: const [
        _QuizOption(value: 'withdrawal', label: 'Withdrawal / feeling worse', icon: LucideIcons.thermometer),
        _QuizOption(value: 'boredom', label: 'Having nothing to replace it with', icon: LucideIcons.coffee),
        _QuizOption(value: 'identity', label: 'Not knowing who I am without it', icon: LucideIcons.userX),
        _QuizOption(value: 'failure_again', label: 'Failing again and feeling worthless', icon: LucideIcons.xCircle),
        _QuizOption(value: 'forever', label: 'The idea of "never again" forever', icon: LucideIcons.infinity),
        _QuizOption(value: 'no_fear', label: "I'm ready, no major fears", icon: LucideIcons.checkCircle),
      ],
      selectedValue: _biggestFear,
      onSelected: (value) {
        setState(() => _biggestFear = value);
      },
      onContinue: _nextPage,
    );
  }

  // Q11: Check-in Style
  Widget _buildCheckInStylePage() {
    return _QuizPage(
      question: "Pick your check-in style",
      options: const [
        _QuizOption(value: 'daily_detailed', label: 'Daily detailed check-in (3-5 min)', icon: LucideIcons.clipboardList),
        _QuizOption(value: 'daily_quick', label: 'Daily quick mood (30 sec)', icon: LucideIcons.checkSquare),
        _QuizOption(value: 'every_other_day', label: 'Every other day', icon: LucideIcons.calendar),
        _QuizOption(value: 'weekly_only', label: 'Weekly reflection only', icon: LucideIcons.calendar),
        _QuizOption(value: 'manual_only', label: "I'll check in manually when I want", icon: LucideIcons.hand),
      ],
      selectedValue: _checkInStyle,
      onSelected: (value) {
        setState(() => _checkInStyle = value);
      },
      onContinue: _nextPage,
    );
  }

  // Q12: Check-in Time
  Widget _buildCheckInTimePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          const Text(
            "What time should we check in?",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 40),
          // Preset times
          _TimePresetButton(
            label: 'Morning (8:00 AM)',
            time: const TimeOfDay(hour: 8, minute: 0),
            isSelected: _checkInTime.hour == 8 && _checkInTime.minute == 0,
            onTap: () {
              setState(() => _checkInTime = const TimeOfDay(hour: 8, minute: 0));
              HapticHelper.light();
            },
          ),
          const SizedBox(height: 12),
          _TimePresetButton(
            label: 'Midday (12:00 PM)',
            time: const TimeOfDay(hour: 12, minute: 0),
            isSelected: _checkInTime.hour == 12 && _checkInTime.minute == 0,
            onTap: () {
              setState(() => _checkInTime = const TimeOfDay(hour: 12, minute: 0));
              HapticHelper.light();
            },
          ),
          const SizedBox(height: 12),
          _TimePresetButton(
            label: 'Evening (8:00 PM)',
            time: const TimeOfDay(hour: 20, minute: 0),
            isSelected: _checkInTime.hour == 20 && _checkInTime.minute == 0,
            onTap: () {
              setState(() => _checkInTime = const TimeOfDay(hour: 20, minute: 0));
              HapticHelper.light();
            },
          ),
          const SizedBox(height: 12),
          _TimePresetButton(
            label: 'Night (10:00 PM)',
            time: const TimeOfDay(hour: 22, minute: 0),
            isSelected: _checkInTime.hour == 22 && _checkInTime.minute == 0,
            onTap: () {
              setState(() => _checkInTime = const TimeOfDay(hour: 22, minute: 0));
              HapticHelper.light();
            },
          ),
          const SizedBox(height: 24),
          // Custom time picker
          _CustomTimeButton(
            currentTime: _checkInTime,
            onTimePicked: (time) {
              setState(() => _checkInTime = time);
              HapticHelper.medium();
            },
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _completeOnboarding,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B7FF4),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Get Started',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Single-select quiz page widget
class _QuizPage extends StatelessWidget {
  final String question;
  final List<_QuizOption> options;
  final String? selectedValue;
  final Function(String) onSelected;
  final VoidCallback onContinue;

  const _QuizPage({
    required this.question,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Text(
            question,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.separated(
              itemCount: options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = selectedValue == option.value;
                return _OptionCard(
                  label: option.label,
                  icon: option.icon,
                  isSelected: isSelected,
                  onTap: () {
                    HapticHelper.medium();
                    onSelected(option.value);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: selectedValue != null ? onContinue : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B7FF4),
                disabledBackgroundColor: const Color(0xFF3A3A42),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Multi-select quiz page widget
class _MultiSelectQuizPage extends StatelessWidget {
  final String question;
  final String? subtitle;
  final int maxSelections;
  final List<_QuizOption> options;
  final List<String> selectedValues;
  final Function(List<String>) onChanged;
  final VoidCallback onContinue;

  const _MultiSelectQuizPage({
    required this.question,
    this.subtitle,
    required this.maxSelections,
    required this.options,
    required this.selectedValues,
    required this.onChanged,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Text(
            question,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B6B78),
              ),
            ),
          ],
          const SizedBox(height: 32),
          Expanded(
            child: ListView.separated(
              itemCount: options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = selectedValues.contains(option.value);
                final canSelect = selectedValues.length < maxSelections || isSelected;
                return _OptionCard(
                  label: option.label,
                  icon: option.icon,
                  isSelected: isSelected,
                  enabled: canSelect,
                  onTap: canSelect
                      ? () {
                          HapticHelper.light();
                          if (isSelected) {
                            onChanged(selectedValues.where((v) => v != option.value).toList());
                          } else {
                            onChanged([...selectedValues, option.value]);
                          }
                        }
                      : null,
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: selectedValues.isNotEmpty ? onContinue : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B7FF4),
                disabledBackgroundColor: const Color(0xFF3A3A42),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Option card widget
class _OptionCard extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final bool enabled;
  final VoidCallback? onTap;

  const _OptionCard({
    required this.label,
    this.icon,
    required this.isSelected,
    this.enabled = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF141419),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF8B7FF4) : const Color(0xFF2A2A32),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 20,
                color: isSelected ? const Color(0xFF8B7FF4) : const Color(0xFF6B6B78),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  color: enabled ? Colors.white : const Color(0xFF6B6B78),
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                LucideIcons.checkCircle,
                size: 20,
                color: Color(0xFF8B7FF4),
              ),
          ],
        ),
      ),
    );
  }
}

// Quiz option model
class _QuizOption {
  final String value;
  final String label;
  final IconData? icon;

  const _QuizOption({
    required this.value,
    required this.label,
    this.icon,
  });
}

// Time preset button
class _TimePresetButton extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimePresetButton({
    required this.label,
    required this.time,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF141419),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF8B7FF4) : const Color(0xFF2A2A32),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            const Icon(LucideIcons.clock, size: 20, color: Color(0xFF6B6B78)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  color: Colors.white,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                LucideIcons.checkCircle,
                size: 20,
                color: Color(0xFF8B7FF4),
              ),
          ],
        ),
      ),
    );
  }
}

// Custom time picker button
class _CustomTimeButton extends StatelessWidget {
  final TimeOfDay currentTime;
  final Function(TimeOfDay) onTimePicked;

  const _CustomTimeButton({
    required this.currentTime,
    required this.onTimePicked,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: currentTime,
        );
        if (time != null) {
          onTimePicked(time);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF141419),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2A2A32)),
        ),
        child: const Row(
          children: [
            Icon(LucideIcons.clock, size: 20, color: Color(0xFF8B7FF4)),
            SizedBox(width: 12),
            Text(
              'Pick custom time',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF8B7FF4),
                fontWeight: FontWeight.w500,
              ),
            ),
            Spacer(),
            Icon(LucideIcons.chevronRight, size: 20, color: Color(0xFF6B6B78)),
          ],
        ),
      ),
    );
  }
}
