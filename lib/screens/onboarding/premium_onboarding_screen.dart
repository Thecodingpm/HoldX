import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../main_shell.dart';

/// Premium 4-step onboarding replacing the old 12-step quiz.
/// Step 1: Motivational quote
/// Step 2: Minimal survey (4 questions)
/// Step 3: Recovery estimate
/// Step 4: Community teaser
class PremiumOnboardingScreen extends StatefulWidget {
  const PremiumOnboardingScreen({super.key});

  @override
  State<PremiumOnboardingScreen> createState() => _PremiumOnboardingScreenState();
}

class _PremiumOnboardingScreenState extends State<PremiumOnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Survey answers
  String? _frequency;
  String? _hardestTime;
  String? _goal;
  double _motivation = 0.7;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: AppTheme.curveSmooth,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: AppTheme.curveSmooth,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    final appState = context.read<AppState>();

    // Save minimal profile — existing saveOnboardingData expects UserProfile,
    // so we import and construct with required fields only.
    // For the simplified flow, we skip the heavy quiz data.
    await appState.initializeStreak();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('quiz_completed', true);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainShell(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            if (_currentPage > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Row(
                  children: [
                    if (_currentPage > 0)
                      GestureDetector(
                        onTap: _previousPage,
                        child: const Icon(
                          Icons.arrow_back_ios_rounded,
                          size: 20,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _StepIndicator(
                        totalSteps: 4,
                        currentStep: _currentPage,
                      ),
                    ),
                    const SizedBox(width: 36),
                  ],
                ),
              ),

            // Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) => setState(() => _currentPage = page),
                children: [
                  _buildMotivationalPage(),
                  _buildSurveyPage(),
                  _buildRecoveryEstimatePage(),
                  _buildCommunityTeaserPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== STEP 1: MOTIVATIONAL QUOTE ==========
  Widget _buildMotivationalPage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),

            // Glow orb
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppTheme.gradientAccent,
                shape: BoxShape.circle,
                boxShadow: AppTheme.glowShadow(AppTheme.primary, intensity: 0.3),
              ),
              child: const Icon(Icons.spa_rounded, color: Colors.white, size: 36),
            ),

            const SizedBox(height: 48),

            // Quote
            const Text(
              '"The secret of change\nis to focus all of your energy\nnot on fighting the old,\nbut on building the new."',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 22,
                fontWeight: FontWeight.w300,
                color: AppTheme.textPrimary,
                height: 1.6,
                letterSpacing: -0.3,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              '— Socrates',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary.withValues(alpha: 0.7),
              ),
            ),

            const Spacer(flex: 3),

            // CTA
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _nextPage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Start Your Journey',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ========== STEP 2: MINIMAL SURVEY ==========
  Widget _buildSurveyPage() {
    final canContinue = _frequency != null && _hardestTime != null && _goal != null;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tell us a little\nabout yourself',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'This helps personalize your experience',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 32),

          // Q1: Frequency
          _SurveyQuestion(
            label: 'How often do you struggle?',
            options: const ['Daily', 'Few times a week', 'Weekly', 'Monthly'],
            selected: _frequency,
            onSelected: (v) => setState(() => _frequency = v),
          ),

          const SizedBox(height: 28),

          // Q2: Hardest time
          _SurveyQuestion(
            label: 'What time of day is hardest?',
            options: const ['Morning', 'Afternoon', 'Evening', 'Late Night'],
            selected: _hardestTime,
            onSelected: (v) => setState(() => _hardestTime = v),
          ),

          const SizedBox(height: 28),

          // Q3: Goal
          _SurveyQuestion(
            label: 'What\'s your main goal?',
            options: const ['Quit completely', 'Reduce significantly', 'Build awareness'],
            selected: _goal,
            onSelected: (v) => setState(() => _goal = v),
          ),

          const SizedBox(height: 28),

          // Q4: Motivation slider
          const Text(
            'How motivated are you right now?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('😔', style: TextStyle(fontSize: 20)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppTheme.primary,
                    inactiveTrackColor: AppTheme.surfaceElevated,
                    thumbColor: AppTheme.primary,
                    overlayColor: AppTheme.primary.withValues(alpha: 0.1),
                    trackHeight: 6,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                  ),
                  child: Slider(
                    value: _motivation,
                    onChanged: (v) => setState(() => _motivation = v),
                  ),
                ),
              ),
              const Text('🔥', style: TextStyle(fontSize: 20)),
            ],
          ),

          const SizedBox(height: 40),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: canContinue ? _nextPage : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: canContinue ? AppTheme.primary : AppTheme.surfaceElevated,
                disabledBackgroundColor: AppTheme.surfaceElevated,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========== STEP 3: RECOVERY ESTIMATE ==========
  Widget _buildRecoveryEstimatePage() {
    // Estimate based on frequency
    String estimate = '60–90';
    if (_frequency == 'Daily') {
      estimate = '90–120';
    } else if (_frequency == 'Monthly') {
      estimate = '30–60';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),

          // Brain icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.surfaceElevated,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: const Icon(Icons.psychology_rounded, color: AppTheme.accent, size: 36),
          ),

          const SizedBox(height: 32),

          const Text(
            'Your Recovery Estimate',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 24),

          // Estimate card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
              boxShadow: AppTheme.glowShadow(AppTheme.primary, intensity: 0.08),
            ),
            child: Column(
              children: [
                Text(
                  '~$estimate days',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 42,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'for significant brain recovery',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Disclaimer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'This is a general estimate based on research. Everyone\'s journey is different. Consult a professional for personalized guidance.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                color: AppTheme.textTertiary,
                height: 1.5,
              ),
            ),
          ),

          const Spacer(flex: 3),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _nextPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ========== STEP 4: COMMUNITY TEASER ==========
  Widget _buildCommunityTeaserPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),

          // Community icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: AppTheme.gradientAccent,
              shape: BoxShape.circle,
              boxShadow: AppTheme.glowShadow(AppTheme.accent, intensity: 0.25),
            ),
            child: const Icon(Icons.people_rounded, color: Colors.white, size: 36),
          ),

          const SizedBox(height: 32),

          const Text(
            'You\'re Not Alone',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Join thousands of others on the same journey. Share progress, get support, and stay motivated together.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              color: AppTheme.textSecondary,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 32),

          // Feature pills
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _FeaturePill(icon: Icons.groups_rounded, label: 'Groups'),
              _FeaturePill(icon: Icons.forum_rounded, label: 'Posts'),
              _FeaturePill(icon: Icons.emoji_events_rounded, label: 'Milestones'),
              _FeaturePill(icon: Icons.favorite_rounded, label: 'Support'),
            ],
          ),

          const SizedBox(height: 16),

          Text(
            'Available after login',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: AppTheme.textTertiary.withValues(alpha: 0.6),
            ),
          ),

          const Spacer(flex: 3),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _completeOnboarding,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Let\'s Begin',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ========== HELPER WIDGETS ==========

class _StepIndicator extends StatelessWidget {
  final int totalSteps;
  final int currentStep;

  const _StepIndicator({required this.totalSteps, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        final isActive = index <= currentStep;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 4,
            margin: EdgeInsets.only(right: index < totalSteps - 1 ? 6 : 0),
            decoration: BoxDecoration(
              color: isActive ? AppTheme.primary : AppTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

class _SurveyQuestion extends StatelessWidget {
  final String label;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  const _SurveyQuestion({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selected == option;
            return GestureDetector(
              onTap: () => onSelected(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primary.withValues(alpha: 0.15)
                      : AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppTheme.primary : AppTheme.borderLight,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
