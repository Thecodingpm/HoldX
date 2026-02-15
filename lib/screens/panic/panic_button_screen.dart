import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import '../../services/database_service.dart';
import '../../models/urge_event.dart';
import '../../utils/haptic_helper.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/premium_button.dart';

class PanicButtonScreen extends StatefulWidget {
  const PanicButtonScreen({super.key});

  @override
  State<PanicButtonScreen> createState() => _PanicButtonScreenState();
}

class _PanicButtonScreenState extends State<PanicButtonScreen>
    with TickerProviderStateMixin {
  String? _selectedActivity;
  bool _isTimerRunning = false;
  int _secondsRemaining = 0;
  Timer? _timer;

  late AnimationController _fadeController;
  late AnimationController _quoteController;
  int _quoteIndex = 0;

  static const _quotes = [
    'This feeling is temporary. You are permanent.',
    'You are stronger than your urges.',
    'Every second you resist, you grow.',
    'Breathe. You\'ve survived every hard moment before this.',
    'Your future self will thank you.',
    'The urge will pass whether you act on it or not.',
    'You are not your thoughts. You are your choices.',
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();

    _quoteController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();

    _quoteController.addListener(() {
      if (_quoteController.value >= 0.99) {
        setState(() {
          _quoteIndex = (_quoteIndex + 1) % _quotes.length;
        });
      }
    });

    _quoteIndex = Random().nextInt(_quotes.length);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeController.dispose();
    _quoteController.dispose();
    super.dispose();
  }

  void _startActivity(String activity, int seconds) {
    HapticHelper.medium();
    setState(() {
      _selectedActivity = activity;
      _isTimerRunning = true;
      _secondsRemaining = seconds;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        } else {
          _completeActivity();
        }
      });
    });
  }

  void _completeActivity() {
    _timer?.cancel();
    HapticHelper.heavy();

    final event = UrgeEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      copingStrategy: _selectedActivity!,
      completed: true,
      triggerCategory: null,
    );

    DatabaseService.instance.saveUrgeEvent(event);

    setState(() {
      _isTimerRunning = false;
      _selectedActivity = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.celebration_rounded, color: Colors.white),
            SizedBox(width: 12),
            Text('You made it through! 💪'),
          ],
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  void _cancelActivity() {
    _timer?.cancel();
    HapticHelper.light();
    setState(() {
      _isTimerRunning = false;
      _selectedActivity = null;
      _secondsRemaining = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () {
            HapticHelper.light();
            _timer?.cancel();
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Calm Space',
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: FadeTransition(
        opacity: CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
        child: _isTimerRunning ? _buildTimerView() : _buildActivitiesView(),
      ),
    );
  }

  Widget _buildActivitiesView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),

          // ── BREATHING ANIMATION ──
          Center(
            child: SizedBox(
              height: 160,
              width: 160,
              child: Lottie.asset(
                'assets/Breathing animation.json',
                fit: BoxFit.contain,
                repeat: true,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // ── ROTATING MOTIVATIONAL QUOTE ──
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: Container(
              key: ValueKey(_quoteIndex),
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primary.withValues(alpha: 0.08),
                    AppTheme.accent.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    LucideIcons.quote,
                    color: AppTheme.primary,
                    size: 20,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _quotes[_quoteIndex],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Quick Activities',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 14),

          // Activity cards
          _ActivityCard(
            icon: LucideIcons.wind,
            title: 'Breathing Exercise',
            subtitle: '2 minutes of deep breaths',
            duration: 120,
            color: AppTheme.info,
            onTap: () => _startActivity('Breathing Exercise', 120),
          ),
          const SizedBox(height: 10),
          _ActivityCard(
            icon: LucideIcons.footprints,
            title: 'Take a Walk',
            subtitle: '5 minutes outside',
            duration: 300,
            color: AppTheme.success,
            onTap: () => _startActivity('Take a Walk', 300),
          ),
          const SizedBox(height: 10),
          _ActivityCard(
            icon: LucideIcons.droplet,
            title: 'Cold Water Splash',
            subtitle: '1 minute reset',
            duration: 60,
            color: AppTheme.primary,
            onTap: () => _startActivity('Cold Water Splash', 60),
          ),
          const SizedBox(height: 10),
          _ActivityCard(
            icon: LucideIcons.book,
            title: 'Read / Journal',
            subtitle: '10 minutes reflection',
            duration: 600,
            color: AppTheme.accent,
            onTap: () => _startActivity('Read/Journal', 600),
          ),

          const SizedBox(height: 20),

          // ── CALL A FRIEND BUTTON ──
          const Text(
            'Reach Out',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          GestureDetector(
            onTap: () async {
              HapticHelper.medium();
              final uri = Uri(scheme: 'tel', path: '');
              if (await canLaunchUrl(uri)) {
                launchUrl(uri);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.warning.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      LucideIcons.phone,
                      color: AppTheme.warning,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Call a Friend',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Talk to someone you trust',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    LucideIcons.externalLink,
                    color: AppTheme.textTertiary,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildTimerView() {
    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;
    final totalDuration = _getActivityDuration(_selectedActivity!);
    final progress = 1 - (_secondsRemaining / totalDuration);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Timer circle
            SizedBox(
              width: 250,
              height: 250,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Progress ring
                  SizedBox(
                    width: 250,
                    height: 250,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      backgroundColor: AppTheme.surfaceElevated,
                      valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
                    ),
                  ),

                  // Timer text
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 52,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedActivity!,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Encouragement
            GlassCard(
              child: Text(
                _getEncouragement(progress),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Cancel button
            SecondaryButton(
              text: 'Cancel',
              icon: LucideIcons.x,
              onPressed: _cancelActivity,
            ),
          ],
        ),
      ),
    );
  }

  int _getActivityDuration(String activity) {
    switch (activity) {
      case 'Breathing Exercise':
        return 120;
      case 'Take a Walk':
      case 'Call Someone':
        return 300;
      case 'Cold Water Splash':
        return 60;
      case 'Read/Journal':
        return 600;
      default:
        return 300;
    }
  }

  String _getEncouragement(double progress) {
    if (progress < 0.25) {
      return 'You\'re doing great. Take it one breath at a time.';
    } else if (progress < 0.5) {
      return 'Keep going. You\'re stronger than the urge.';
    } else if (progress < 0.75) {
      return 'More than halfway there. You\'ve got this!';
    } else {
      return 'Almost done! You\'re proving your strength.';
    }
  }
}

class _ActivityCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int duration;
  final Color color;
  final VoidCallback onTap;

  const _ActivityCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedGlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            LucideIcons.chevronRight,
            color: AppTheme.textTertiary,
            size: 20,
          ),
        ],
      ),
    );
  }
}
