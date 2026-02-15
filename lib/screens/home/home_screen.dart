import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import '../../services/app_state.dart';
import '../../utils/haptic_helper.dart';
import '../../theme/app_theme.dart';
import '../../widgets/smooth_page_route.dart';
import '../check_in/daily_check_in_screen.dart';
import '../blocking/blocklist_screen.dart';
import '../intervention/urge_intercept_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  Timer? _timer;
  DateTime _now = DateTime.now();

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _breatheController;
  int _plantIndex = 0;
  Timer? _plantTimer;
  late Animation<double> _breatheAnimation;

  /// Plant Lottie assets mapped to streak progression
  static const _plantAssets = [
    'assets/animations/plants/tree/seed.json',       // 0 days
    'assets/animations/plants/tree/Plant 1.json',     // 1-6 days
    'assets/animations/plants/tree/Planta 2.json',    // 7-29 days
    'assets/animations/plants/tree/Plant 3.json',     // 30+ days
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _breatheController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);

    _breatheAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _breatheController, curve: Curves.easeInOut),
    );

    // Cycle plant animations every 30 seconds
    _plantTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() {
          _plantIndex = (_plantIndex + 1) % _plantAssets.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _plantTimer?.cancel();
    _fadeController.dispose();
    _breatheController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = _now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _getMotivation(int days) {
    if (days == 0) return 'Plant your seed. Begin the journey.';
    if (days == 1) return 'Day one done — you\'re already growing';
    if (days < 7) return 'Your roots are getting stronger';
    if (days < 14) return 'One week — watch yourself bloom';
    if (days < 30) return 'Real growth is happening inside you';
    if (days < 60) return 'A month of strength — incredible';
    if (days < 90) return 'You\'re rewriting your story';
    return 'You\'ve built something extraordinary';
  }

  /// Stage label for the current growth
  String _getStageName(int days) {
    if (days <= 0) return 'Seed';
    if (days < 7) return 'Sprout';
    if (days < 14) return 'Growing';
    if (days < 30) return 'Blooming';
    if (days < 60) return 'Thriving';
    if (days < 90) return 'Flourishing';
    return 'Mighty Oak';
  }

  String _formatDate(DateTime d) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    const weekdays = [
      '', 'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday',
    ];
    return '${weekdays[d.weekday]}, ${months[d.month]} ${d.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: SafeArea(
        child: Consumer<AppState>(
          builder: (context, appState, child) {
            if (appState.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              );
            }

            final currentDays = appState.userProfile?.currentDays ?? 0;
            final hasCheckedIn = appState.hasCheckedInToday;
            final streak = appState.currentStreak;
            final longestDays = streak?.longestDays ?? 0;
            final elapsed = streak != null
                ? _now.difference(streak.startDate)
                : Duration.zero;
            final h = elapsed.inHours % 24;
            final m = elapsed.inMinutes % 60;
            final s = elapsed.inSeconds % 60;

            return FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      // ── HEADER ──
                      _buildHeader(),

                      const SizedBox(height: 28),

                      // ── PLANT HERO ANIMATION ──
                      _PlantHero(
                        assetPath: _plantAssets[_plantIndex],
                        stageName: _getStageName(currentDays),
                        currentDays: currentDays,
                        breatheAnimation: _breatheAnimation,
                      ),

                      const SizedBox(height: 24),

                      // ── STREAK COUNT ──
                      _StreakDisplay(
                        currentDays: currentDays,
                        longestDays: longestDays,
                      ),

                      const SizedBox(height: 8),

                      // ── MOTIVATION TEXT ──
                      Text(
                        _getMotivation(currentDays),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textSecondary,
                          height: 1.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── LIVE TIMER ──
                      _LiveTimer(
                        hours: h,
                        minutes: m,
                        seconds: s,
                      ),

                      const SizedBox(height: 28),

                      // ── MILESTONE BAR ──
                      _MilestoneBar(currentDays: currentDays),

                      const SizedBox(height: 28),

                      // ── QUICK ACTIONS ──
                      _buildQuickActions(hasCheckedIn),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getGreeting(),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatDate(_now),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.primary.withValues(alpha: 0.15),
              width: 1.5,
            ),
          ),
          child: const Icon(
            Icons.person_outline_rounded,
            size: 20,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(bool hasCheckedIn) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _SoftAction(
          icon: Icons.check_circle_outline_rounded,
          label: 'Check-in',
          color: AppTheme.success,
          isDone: hasCheckedIn,
          onTap: () {
            HapticHelper.medium();
            context.pushSmooth(const DailyCheckInScreen());
          },
        ),
        _SoftAction(
          icon: Icons.shield_outlined,
          label: 'Blocking',
          color: AppTheme.info,
          onTap: () {
            HapticHelper.medium();
            context.pushSmooth(const BlocklistScreen());
          },
        ),
        _SoftAction(
          icon: Icons.favorite_outline_rounded,
          label: 'I Need Help',
          color: const Color(0xFFE0A0A0),
          onTap: () {
            HapticHelper.medium();
            Navigator.of(context).push(
              PageRouteBuilder(
                opaque: false,
                pageBuilder: (c, a, sa) => const UrgeInterceptScreen(),
                transitionsBuilder: (c, a, sa, child) =>
                    FadeTransition(opacity: a, child: child),
                transitionDuration: const Duration(milliseconds: 300),
              ),
            );
          },
        ),
      ],
    );
  }
}

// ========================================================================
// PLANT HERO — Lottie animation as the centerpiece
// ========================================================================

class _PlantHero extends StatelessWidget {
  final String assetPath;
  final String stageName;
  final int currentDays;
  final Animation<double> breatheAnimation;

  const _PlantHero({
    required this.assetPath,
    required this.stageName,
    required this.currentDays,
    required this.breatheAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Lottie plant with breathing glow
        AnimatedBuilder(
          animation: breatheAnimation,
          builder: (context, child) {
            final glow = breatheAnimation.value * 0.15;
            return Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.success.withValues(alpha: 0.08 + glow),
                    blurRadius: 40 + breatheAnimation.value * 20,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: child,
            );
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            child: Lottie.asset(
              assetPath,
              key: ValueKey(assetPath),
              width: 240,
              height: 240,
              fit: BoxFit.contain,
              repeat: true,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Stage badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.success.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🌱', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                stageName,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.success,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ========================================================================
// STREAK DISPLAY — Clean big number
// ========================================================================

class _StreakDisplay extends StatelessWidget {
  final int currentDays;
  final int longestDays;

  const _StreakDisplay({
    required this.currentDays,
    required this.longestDays,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Big streak number
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFF5F5F7), Color(0xFFB8B5FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(bounds),
          child: Text(
            '$currentDays',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 56,
              fontWeight: FontWeight.w200,
              color: Colors.white,
              letterSpacing: -3,
              height: 1.0,
            ),
          ),
        ),
        Text(
          currentDays == 1 ? 'day clean' : 'days clean',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
            letterSpacing: 1,
          ),
        ),
        if (longestDays > 0) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.emoji_events_rounded,
                  size: 14, color: AppTheme.warning),
              const SizedBox(width: 4),
              Text(
                'Best: $longestDays days',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// ========================================================================
// LIVE TIMER — Minimal card with elapsed time
// ========================================================================

class _LiveTimer extends StatelessWidget {
  final int hours;
  final int minutes;
  final int seconds;

  const _LiveTimer({
    required this.hours,
    required this.minutes,
    required this.seconds,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Clock icon
          Icon(
            Icons.access_time_rounded,
            size: 18,
            color: AppTheme.primary.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 12),
          // Timer digits
          _TimerDigit(value: hours, label: 'h'),
          _TimerSeparator(),
          _TimerDigit(value: minutes, label: 'm'),
          _TimerSeparator(),
          _TimerDigit(value: seconds, label: 's'),
        ],
      ),
    );
  }
}

class _TimerDigit extends StatelessWidget {
  final int value;
  final String label;

  const _TimerDigit({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          value.toString().padLeft(2, '0'),
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(width: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppTheme.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _TimerSeparator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        ':',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.w300,
          color: AppTheme.textTertiary,
        ),
      ),
    );
  }
}

// ========================================================================
// MILESTONE PROGRESS BAR
// ========================================================================

class _MilestoneBar extends StatelessWidget {
  final int currentDays;

  const _MilestoneBar({required this.currentDays});

  static const _milestones = [7, 14, 30, 60, 90, 180, 365];

  @override
  Widget build(BuildContext context) {
    int nextMilestone = _milestones.last;
    int prevMilestone = 0;
    for (final m in _milestones) {
      if (currentDays < m) {
        nextMilestone = m;
        break;
      }
      prevMilestone = m;
    }

    final range = nextMilestone - prevMilestone;
    final progress = range > 0
        ? ((currentDays - prevMilestone) / range).clamp(0.0, 1.0)
        : 1.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.flag_rounded,
                      size: 16, color: AppTheme.primary),
                  const SizedBox(width: 8),
                  const Text(
                    'Next Goal',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              Text(
                '$nextMilestone days',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.gradientAccent,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha: 0.4),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$currentDays days',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textTertiary,
                ),
              ),
              Text(
                '${nextMilestone - currentDays} to go',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ========================================================================
// SOFT ACTION BUTTONS
// ========================================================================

class _SoftAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDone;
  final VoidCallback onTap;

  const _SoftAction({
    required this.icon,
    required this.label,
    required this.color,
    this.isDone = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isDone
                  ? color.withValues(alpha: 0.12)
                  : AppTheme.surfaceElevated,
              shape: BoxShape.circle,
              border: Border.all(
                color: isDone
                    ? color.withValues(alpha: 0.3)
                    : AppTheme.borderMedium,
                width: 1,
              ),
            ),
            child: Icon(
              isDone ? Icons.check_rounded : icon,
              size: 24,
              color: isDone ? color : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDone ? color : AppTheme.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
