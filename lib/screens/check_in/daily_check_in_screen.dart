import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../services/app_state.dart';
import '../../utils/haptic_helper.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/premium_button.dart';

class DailyCheckInScreen extends StatefulWidget {
  const DailyCheckInScreen({super.key});

  @override
  State<DailyCheckInScreen> createState() => _DailyCheckInScreenState();
}

class _DailyCheckInScreenState extends State<DailyCheckInScreen> {
  int? _selectedMood;
  String? _selectedStatus;
  final TextEditingController _noteController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submitCheckIn() async {
    if (_selectedMood == null || _selectedStatus == null) return;

    setState(() => _isSubmitting = true);

    HapticHelper.heavy();
    await context.read<AppState>().submitDailyCheckIn(
          moodRating: _selectedMood!,
          dayStatus: _selectedStatus!,
          note: _noteController.text.isEmpty ? null : _noteController.text,
        );

    if (!mounted) return;

    // Show success and go back
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _selectedStatus == 'clean'
              ? 'Excellent work! Keep it up 💪'
              : 'Thank you for your honesty. Tomorrow is a new day.',
        ),
        backgroundColor: AppTheme.surfaceElevated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _selectedMood != null && _selectedStatus != null;

    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () {
            HapticHelper.light();
            Navigator.pop(context);
          },
        ),
        title: const Text('Daily Check-In'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(AppTheme.spacing5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mood section
            Text(
              'How are you feeling?',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.spacing4),
            _buildMoodSelector(),

            const SizedBox(height: AppTheme.spacing8),

            // Status section
            Text(
              'Today\'s status',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.spacing4),
            _buildStatusSelector(),

            const SizedBox(height: AppTheme.spacing8),

            // Notes section
            Text(
              'Any notes? (optional)',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.spacing4),
            GlassCard(
              child: TextField(
                controller: _noteController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'How was your day? Any challenges or wins?',
                  border: InputBorder.none,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),

            const SizedBox(height: AppTheme.spacing8),

            // Submit button
            SizedBox(
              width: double.infinity,
              child: PremiumButton(
                text: 'Submit Check-In',
                icon: LucideIcons.check,
                onPressed: canSubmit ? _submitCheckIn : () {},
                isLoading: _isSubmitting,
                backgroundColor: canSubmit ? AppTheme.primary : AppTheme.surfaceElevated,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodSelector() {
    return Wrap(
      spacing: AppTheme.spacing3,
      runSpacing: AppTheme.spacing3,
      children: [
        _MoodChip(
          icon: LucideIcons.smile,
          label: 'Great',
          value: 1,
          isSelected: _selectedMood == 1,
          onTap: () {
            HapticHelper.light();
            setState(() => _selectedMood = 1);
          },
        ),
        _MoodChip(
          icon: LucideIcons.meh,
          label: 'Okay',
          value: 2,
          isSelected: _selectedMood == 2,
          onTap: () {
            HapticHelper.light();
            setState(() => _selectedMood = 2);
          },
        ),
        _MoodChip(
          icon: LucideIcons.frown,
          label: 'Struggling',
          value: 3,
          isSelected: _selectedMood == 3,
          onTap: () {
            HapticHelper.light();
            setState(() => _selectedMood = 3);
          },
        ),
      ],
    );
  }

  Widget _buildStatusSelector() {
    return Column(
      children: [
        _StatusCard(
          icon: LucideIcons.checkCircle,
          title: 'Clean Day',
          subtitle: 'Stayed strong today',
          value: 'clean',
          isSelected: _selectedStatus == 'clean',
          color: AppTheme.success,
          onTap: () {
            HapticHelper.medium();
            setState(() => _selectedStatus = 'clean');
          },
        ),
        const SizedBox(height: AppTheme.spacing3),
        _StatusCard(
          icon: LucideIcons.alertCircle,
          title: 'Close Call',
          subtitle: 'Had urges but stayed clean',
          value: 'close_call',
          isSelected: _selectedStatus == 'close_call',
          color: AppTheme.warning,
          onTap: () {
            HapticHelper.medium();
            setState(() => _selectedStatus = 'close_call');
          },
        ),
        const SizedBox(height: AppTheme.spacing3),
        _StatusCard(
          icon: LucideIcons.xCircle,
          title: 'Relapse',
          subtitle: 'Being honest to move forward',
          value: 'relapse',
          isSelected: _selectedStatus == 'relapse',
          color: AppTheme.error,
          onTap: () {
            HapticHelper.medium();
            setState(() => _selectedStatus = 'relapse');
          },
        ),
      ],
    );
  }
}

class _MoodChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.durationFast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacing4,
          vertical: AppTheme.spacing3,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withValues(alpha: 0.2) : AppTheme.surfaceElevated,
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.borderLight,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            ),
            const SizedBox(width: AppTheme.spacing2),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String value;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _StatusCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.durationNormal,
        padding: const EdgeInsets.all(AppTheme.spacing4),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : AppTheme.surfaceElevated,
          border: Border.all(
            color: isSelected ? color : AppTheme.borderLight,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected ? color.withValues(alpha: 0.2) : AppTheme.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: Icon(
                icon,
                color: isSelected ? color : AppTheme.textTertiary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppTheme.spacing4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? color : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                LucideIcons.check,
                color: color,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
