import 'package:flutter/material.dart';
import '../../../models/quiz_answers.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/question_option_card.dart';
import '../../../widgets/motivation_slider.dart';
import 'quiz_results_screen.dart';

class QuizQuestionsScreen extends StatefulWidget {
  const QuizQuestionsScreen({super.key});

  @override
  State<QuizQuestionsScreen> createState() => _QuizQuestionsScreenState();
}

class _QuizQuestionsScreenState extends State<QuizQuestionsScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const _totalPages = 10;

  // Quiz answers
  String? _struggleDuration;
  String? _relapseFrequency;
  String? _triggerSituation;
  String? _hardestTime;
  String? _sleepQuality;
  String? _exerciseFrequency;
  String? _supportSystem;
  String? _previousAttempts;
  String? _mainGoal;
  int _motivationScore = 5;

  bool get _canProceed {
    switch (_currentPage) {
      case 0: return _struggleDuration != null;
      case 1: return _relapseFrequency != null;
      case 2: return _triggerSituation != null;
      case 3: return _hardestTime != null;
      case 4: return _sleepQuality != null;
      case 5: return _exerciseFrequency != null;
      case 6: return _supportSystem != null;
      case 7: return _previousAttempts != null;
      case 8: return _mainGoal != null;
      case 9: return true; // Motivation slider always has value
      default: return false;
    }
  }

  void _nextPage() {
    if (!_canProceed) return;

    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: AppTheme.durationNormal,
        curve: AppTheme.curveSmooth,
      );
    } else {
      // Quiz complete
      final answers = QuizAnswers(
        struggleDuration: _struggleDuration!,
        relapseFrequency: _relapseFrequency!,
        triggerSituation: _triggerSituation!,
        hardestTime: _hardestTime!,
        sleepQuality: _sleepQuality!,
        exerciseFrequency: _exerciseFrequency!,
        supportSystem: _supportSystem!,
        previousAttempts: _previousAttempts!,
        mainGoal: _mainGoal!,
        motivationScore: _motivationScore,
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => QuizResultsScreen(answers: answers),
        ),
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: AppTheme.durationNormal,
        curve: AppTheme.curveSmooth,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) {
                  setState(() => _currentPage = page);
                },
                children: [
                  _buildQ(
                    question: 'How long have you been struggling with this habit?',
                    subtitle: 'This helps us estimate your recovery timeline',
                    options: ['Less than 6 months', '6–12 months', '1-3 years', '3+ years'],
                    selected: _struggleDuration,
                    onSelect: (v) => setState(() => _struggleDuration = v),
                  ),
                  _buildQ(
                    question: 'How often do you typically relapse?',
                    subtitle: 'Be honest — there\'s no judgement here',
                    options: ['Multiple times a day', 'Daily', 'Few times a week', 'Weekly', 'Rarely'],
                    selected: _relapseFrequency,
                    onSelect: (v) => setState(() => _relapseFrequency = v),
                  ),
                  _buildQ(
                    question: 'What usually triggers your urges?',
                    subtitle: 'Understanding triggers is key to breaking free',
                    options: ['Stress & anxiety', 'Boredom', 'Loneliness', 'Social media', 'Late at night'],
                    selected: _triggerSituation,
                    onSelect: (v) => setState(() => _triggerSituation = v),
                  ),
                  _buildQ(
                    question: 'What time of day is hardest for you?',
                    subtitle: 'We\'ll help you prepare for these moments',
                    options: ['Morning', 'Afternoon', 'Evening', 'Night', 'When stressed', 'Random urges'],
                    selected: _hardestTime,
                    onSelect: (v) => setState(() => _hardestTime = v),
                  ),
                  _buildQ(
                    question: 'How would you rate your sleep quality?',
                    subtitle: 'Sleep and recovery are deeply connected',
                    options: ['Great', 'Okay', 'Poor', 'Terrible'],
                    selected: _sleepQuality,
                    onSelect: (v) => setState(() => _sleepQuality = v),
                  ),
                  _buildQ(
                    question: 'How often do you exercise?',
                    subtitle: 'Exercise is one of the strongest recovery tools',
                    options: ['Daily', 'Few times a week', 'Rarely', 'Never'],
                    selected: _exerciseFrequency,
                    onSelect: (v) => setState(() => _exerciseFrequency = v),
                  ),
                  _buildQ(
                    question: 'Do you have a support system?',
                    subtitle: 'People who have support recover faster',
                    options: ['Strong support network', 'A few people', 'One trusted person', 'No one knows'],
                    selected: _supportSystem,
                    onSelect: (v) => setState(() => _supportSystem = v),
                  ),
                  _buildQ(
                    question: 'Have you tried quitting before?',
                    subtitle: 'Every attempt teaches you something valuable',
                    options: ['This is my first try', '1-2 times', 'Many times (4+)', 'Lost count'],
                    selected: _previousAttempts,
                    onSelect: (v) => setState(() => _previousAttempts = v),
                  ),
                  _buildQ(
                    question: 'What is your main goal?',
                    subtitle: 'Your goal shapes your personalized plan',
                    options: ['Quit completely', 'Reduce significantly', 'Build self-control', 'Improve mental clarity', 'Better relationships'],
                    selected: _mainGoal,
                    onSelect: (v) => setState(() => _mainGoal = v),
                  ),
                  _buildMotivationPage(),
                ],
              ),
            ),
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacing6),
      child: Column(
        children: [
          Row(
            children: List.generate(
              _totalPages,
              (index) => Expanded(
                child: Container(
                  height: 3,
                  margin: EdgeInsets.only(
                    right: index < _totalPages - 1 ? 3 : 0,
                  ),
                  decoration: BoxDecoration(
                    color: index <= _currentPage
                        ? AppTheme.primary
                        : AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacing4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${_currentPage + 1} of $_totalPages',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              Text(
                '${(((_currentPage + 1) / _totalPages) * 100).toInt()}%',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQ({
    required String question,
    required String subtitle,
    required List<String> options,
    required String? selected,
    required ValueChanged<String> onSelect,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacing6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppTheme.spacing3),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacing8),
          ...options.map((option) => Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spacing4),
                child: QuestionOptionCard(
                  text: option,
                  isSelected: selected == option,
                  onTap: () => onSelect(option),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildMotivationPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacing6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How motivated are you to change?',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppTheme.spacing3),
          Text(
            'Rate your motivation level — be honest with yourself',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacing10),
          MotivationSlider(
            value: _motivationScore,
            onChanged: (value) {
              setState(() => _motivationScore = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing6),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppTheme.borderLight, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (_currentPage > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousPage,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Back'),
              ),
            ),
          if (_currentPage > 0) const SizedBox(width: AppTheme.spacing4),
          Expanded(
            flex: _currentPage > 0 ? 2 : 1,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                gradient: _canProceed ? AppTheme.gradientAccent : null,
                color: _canProceed ? null : AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _canProceed ? _nextPage : null,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  child: Center(
                    child: Text(
                      _currentPage < _totalPages - 1 ? 'Next' : 'See My Report',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: _canProceed
                                ? Colors.white
                                : AppTheme.textTertiary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
