import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../theme/app_theme.dart';
import '../../utils/haptic_helper.dart';
import '../../widgets/breathing_circle.dart';
import '../../widgets/premium_button.dart';
import '../../services/database_service.dart';
import '../../models/urge_event.dart';

/// Full-screen urge intervention with breathing exercise
class UrgeInterceptScreen extends StatefulWidget {
  final String? futureSelfMessage;

  const UrgeInterceptScreen({
    super.key,
    this.futureSelfMessage,
  });

  @override
  State<UrgeInterceptScreen> createState() => _UrgeInterceptScreenState();
}

class _UrgeInterceptScreenState extends State<UrgeInterceptScreen>
    with TickerProviderStateMixin {
  // Total intervention duration: 90 seconds
  static const int _totalSeconds = 90;
  
  int _secondsRemaining = _totalSeconds;
  int _breathingCycles = 0;
  bool _isCompleted = false;
  Timer? _timer;

  // Grounding messages - rotate every 15 seconds
  final List<String> _groundingMessages = [
    "You're doing great",
    "This feeling will pass",
    "You are stronger than this urge",
    "Focus on your breath",
    "One moment at a time",
    "You've made it this far",
  ];
  int _currentMessageIndex = 0;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    HapticHelper.medium();
    
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    
    _fadeController.forward();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
          
          // Rotate message every 15 seconds
          if (_secondsRemaining % 15 == 0 && _secondsRemaining != _totalSeconds) {
            _currentMessageIndex = (_currentMessageIndex + 1) % _groundingMessages.length;
          }
        } else {
          _completeIntervention();
        }
      });
    });
  }

  void _onBreathingCycleComplete() {
    _breathingCycles++;
    HapticHelper.light();
  }

  void _completeIntervention() {
    _timer?.cancel();
    HapticHelper.heavy();
    
    setState(() {
      _isCompleted = true;
    });

    // Save urge event
    final event = UrgeEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      copingStrategy: 'breathing_exercise',
      completed: true,
      triggerCategory: null,
    );
    
    DatabaseService.instance.saveUrgeEvent(event);
  }

  void _stopAndExit() {
    _timer?.cancel();
    HapticHelper.light();
    
    // Save partial event
    final event = UrgeEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      copingStrategy: 'breathing_exercise',
      completed: false,
      triggerCategory: null,
    );
    
    DatabaseService.instance.saveUrgeEvent(event);
    Navigator.of(context).pop(false);
  }

  void _exitScreen() {
    HapticHelper.light();
    Navigator.of(context).pop(true); // Return true = completed
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: _isCompleted ? _buildCompletionView() : _buildBreathingView(),
        ),
      ),
    );
  }

  Widget _buildBreathingView() {
    final progress = 1 - (_secondsRemaining / _totalSeconds);
    
    return Column(
      children: [
        // Header with back arrow, label, and timer
        Padding(
          padding: const EdgeInsets.all(AppTheme.spacing5),
          child: Row(
            children: [
              // Back arrow
              GestureDetector(
                onTap: _stopAndExit,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    LucideIcons.arrowLeft,
                    size: 20,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Locked indicator
              Row(
                children: [
                  Icon(
                    LucideIcons.lock,
                    size: 16,
                    color: AppTheme.textTertiary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Intervention Active',
                    style: TextStyle(
                      color: AppTheme.textTertiary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              
              const Spacer(),
              
              // Timer
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _formatTime(_secondsRemaining),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),

        const Spacer(),

        // Breathing circle with progress ring
        Stack(
          alignment: Alignment.center,
          children: [
            // Progress ring (outer)
            BreathingProgress(
              progress: progress,
              size: 300,
              strokeWidth: 4,
            ),
            
            // Breathing animation (custom Lottie)
            Lottie.asset(
              'assets/Breathing animation.json',
              width: 220,
              height: 220,
              repeat: true,
            ),
          ],
        ),

        const SizedBox(height: 48),

        // Grounding message
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: Padding(
            key: ValueKey(_currentMessageIndex),
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _groundingMessages[_currentMessageIndex],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ),

        const Spacer(),

        // Bottom section: progress bar + stop button
        Padding(
          padding: const EdgeInsets.all(AppTheme.spacing5),
          child: Column(
            children: [
              // Progress bar
              LinearProgressIndicator(
                value: progress,
                backgroundColor: AppTheme.surfaceElevated,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF34C759),
                ),
                borderRadius: BorderRadius.circular(4),
                minHeight: 4,
              ),
              const SizedBox(height: 16),
              Text(
                'Stay with me. This will pass.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textTertiary,
                ),
              ),
              const SizedBox(height: 20),
              
              // Stop button
              GestureDetector(
                onTap: _stopAndExit,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    border: Border.all(
                      color: AppTheme.borderLight,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.square,
                        size: 16,
                        color: AppTheme.error,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Stop',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionView() {
    return Column(
      children: [
        // Back arrow header
        Padding(
          padding: const EdgeInsets.all(AppTheme.spacing5),
          child: Row(
            children: [
              GestureDetector(
                onTap: _exitScreen,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    LucideIcons.arrowLeft,
                    size: 20,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),

        const Spacer(),

        // Success icon
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                AppTheme.success.withValues(alpha: 0.3),
                AppTheme.success.withValues(alpha: 0.1),
              ],
            ),
          ),
          child: Icon(
            LucideIcons.check,
            size: 48,
            color: AppTheme.success,
          ),
        ),

        const SizedBox(height: 32),

        // Success message
        const Text(
          'You made it through',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          '$_breathingCycles breathing cycles completed',
          style: TextStyle(
            fontSize: 16,
            color: AppTheme.textSecondary,
          ),
        ),

        const SizedBox(height: 48),

        // Future self message (if available)
        if (widget.futureSelfMessage != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.borderLight,
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'A message from yourself',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.futureSelfMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppTheme.textPrimary,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 48),
        ],

        const Spacer(),

        // Continue button
        Padding(
          padding: const EdgeInsets.all(AppTheme.spacing5),
          child: SizedBox(
            width: double.infinity,
            child: PremiumButton(
              text: 'Continue',
              icon: LucideIcons.arrowRight,
              onPressed: _exitScreen,
            ),
          ),
        ),
      ],
    );
  }
}
