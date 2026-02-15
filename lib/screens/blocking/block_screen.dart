import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/blocked_website.dart';
import '../../services/blocking_service.dart';
import '../../utils/haptic_helper.dart';
import '../../theme/app_theme.dart';

class BlockScreen extends StatefulWidget {
  final BlockedWebsite website;
  final String attemptedUrl;

  const BlockScreen({
    super.key,
    required this.website,
    required this.attemptedUrl,
  });

  @override
  State<BlockScreen> createState() => _BlockScreenState();
}

class _BlockScreenState extends State<BlockScreen> {
  final BlockingService _blockingService = BlockingService();
  
  String? _selectedEmotion;
  bool _showingUnlockTimer = false;
  int _remainingSeconds = 30;
  Timer? _timer;

  final List<(String, String, IconData)> _emotions = [
    ('bored', 'Bored', LucideIcons.coffee),
    ('stressed', 'Stressed', LucideIcons.zap),
    ('anxious', 'Anxious', LucideIcons.heartPulse),
    ('lonely', 'Lonely', LucideIcons.users),
  ];

  final List<(String, IconData)> _alternatives = [
    ('Take a 5-min walk', LucideIcons.footprints),
    ('Breathing exercise', LucideIcons.wind),
    ('Journal your thoughts', LucideIcons.bookOpen),
    ('Drink some water', LucideIcons.droplet),
  ];

  @override
  void initState() {
    super.initState();
    _logBlockAttempt();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _logBlockAttempt() async {
    await _blockingService.logBlockAttempt(
      widget.website.id,
      widget.attemptedUrl,
      emotionTag: _selectedEmotion,
    );
  }

  void _selectEmotion(String emotion) {
    HapticHelper.light();
    setState(() => _selectedEmotion = emotion);
    _logBlockAttempt(); // Update with emotion
  }

  void _startUnlockTimer() {
    HapticHelper.heavy();
    setState(() {
      _showingUnlockTimer = true;
      _remainingSeconds = 30;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
        
        // Haptic feedback at milestones
        if (_remainingSeconds == 20 || _remainingSeconds == 10) {
          HapticHelper.medium();
        } else if (_remainingSeconds == 0) {
          HapticHelper.heavy();
        }
      } else {
        timer.cancel();
        _confirmUnlock();
      }
    });
  }

  void _confirmUnlock() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Unlock Website?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You can unlock ${widget.website.domain} for 10 minutes.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'This will be logged as a moment of giving in. Choose mindfully.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              HapticHelper.light();
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close block screen
            },
            child: const Text('Stay Blocked'),
          ),
          TextButton(
            onPressed: () async {
              HapticHelper.heavy();
              await _blockingService.temporarilyUnlock(widget.website.id, 10);
              await _blockingService.logUnlock(
                widget.website.id,
                widget.attemptedUrl,
                10,
                emotionTag: _selectedEmotion,
              );
              
              if (mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close block screen
                
                // Show confirmation
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${widget.website.domain} unlocked for 10 minutes'),
                    backgroundColor: AppTheme.warning,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.warning,
            ),
            child: const Text('Unlock for 10 min'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showingUnlockTimer) {
      return _buildUnlockTimer();
    }

    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),
              
              // Shield icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.shield,
                  size: 50,
                  color: AppTheme.primary,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Title
              Text(
                'You blocked ${widget.website.domain}',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              
              if (widget.website.userNote != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '"${widget.website.userNote}"',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: AppTheme.textPrimary,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '- You, ${_getTimeSinceBlocked()}',
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 32),
              
              // Emotion tags
              Text(
                '💭 How are you feeling?',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _emotions.map((emotion) {
                  final (key, label, icon) = emotion;
                  final isSelected = _selectedEmotion == key;
                  
                  return ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 16),
                        const SizedBox(width: 6),
                        Text(label),
                      ],
                    ),
                    selected: isSelected,
                    onSelected: (_) => _selectEmotion(key),
                    selectedColor: AppTheme.primary.withValues(alpha: 0.2),
                    backgroundColor: AppTheme.surfaceElevated,
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 40),
              
              // Alternatives
              Text(
                '✨ Try instead:',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 16),
              ..._alternatives.map((alt) {
                final (text, icon) = alt;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: AppTheme.success),
                      const SizedBox(width: 12),
                      Text(
                        text,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                );
              }),
              
              const SizedBox(height: 40),
              
              // Actions
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    HapticHelper.light();
                    Navigator.pop(context);
                  },
                  icon: const Icon(LucideIcons.arrowLeft),
                  label: const Text('Back to what I was doing'),
                ),
              ),
              
              const SizedBox(height: 12),
              
              TextButton(
                onPressed: _startUnlockTimer,
                child: const Text('Unlock for 10 min anyway...'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnlockTimer() {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Take a moment',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              Text(
                'This is your choice.\nTake a breath.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              // Countdown circle
              SizedBox(
                width: 200,
                height: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: CircularProgressIndicator(
                        value: _remainingSeconds / 30,
                        strokeWidth: 8,
                        backgroundColor: AppTheme.surfaceElevated,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppTheme.warning,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$_remainingSeconds',
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontSize: 64,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.warning,
                              ),
                        ),
                        Text(
                          'seconds',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 48),
              
              OutlinedButton(
                onPressed: () {
                  HapticHelper.light();
                  _timer?.cancel();
                  Navigator.pop(context);
                },
                child: const Text('Nevermind, go back'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTimeSinceBlocked() {
    final now = DateTime.now();
    final diff = now.difference(widget.website.createdAt);
    
    if (diff.inDays > 0) {
      return '${diff.inDays} ${diff.inDays == 1 ? 'day' : 'days'} ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} ${diff.inHours == 1 ? 'hour' : 'hours'} ago';
    } else {
      return 'just now';
    }
  }
}
