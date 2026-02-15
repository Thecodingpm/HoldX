import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Goal milestones connected to streak progress.
/// Shows a horizontal progress bar with milestone nodes.
class GoalsProgressWidget extends StatelessWidget {
  final int currentDays;

  const GoalsProgressWidget({
    super.key,
    required this.currentDays,
  });

  static const List<_GoalMilestone> _milestones = [
    _GoalMilestone(days: 7, label: 'First Root', emoji: '🌱'),
    _GoalMilestone(days: 30, label: 'Small Plant', emoji: '🌿'),
    _GoalMilestone(days: 90, label: 'Growing Tree', emoji: '🌳'),
    _GoalMilestone(days: 180, label: 'Strong Tree', emoji: '💪'),
    _GoalMilestone(days: 365, label: 'Unbreakable', emoji: '🏆'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacing5),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(color: AppTheme.borderLight, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Growth Journey',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spacing5),
          SizedBox(
            height: 90,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return _buildProgressRow(constraints.maxWidth);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressRow(double totalWidth) {
    final nodeWidth = totalWidth / _milestones.length;

    return Stack(
      children: [
        // Progress line
        Positioned(
          top: 20,
          left: nodeWidth / 2,
          right: nodeWidth / 2,
          child: _buildProgressLine(totalWidth - nodeWidth),
        ),
        // Milestone nodes
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _milestones.map((milestone) {
            final isCompleted = currentDays >= milestone.days;
            final isActive = !isCompleted && _isNextMilestone(milestone);

            return SizedBox(
              width: nodeWidth,
              child: _buildMilestoneNode(milestone, isCompleted, isActive),
            );
          }).toList(),
        ),
      ],
    );
  }

  bool _isNextMilestone(_GoalMilestone milestone) {
    for (final m in _milestones) {
      if (currentDays < m.days) return m == milestone;
    }
    return false;
  }

  Widget _buildProgressLine(double width) {
    // Calculate how far along the total line we are
    double lineProgress = 0;
    final totalSegments = _milestones.length - 1;

    for (int i = 0; i < totalSegments; i++) {
      final start = _milestones[i].days;
      final end = _milestones[i + 1].days;
      if (currentDays >= end) {
        lineProgress += 1 / totalSegments;
      } else if (currentDays >= start) {
        lineProgress += ((currentDays - start) / (end - start)) / totalSegments;
        break;
      } else {
        break;
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 3,
        width: width,
        child: LinearProgressIndicator(
          value: lineProgress.clamp(0.0, 1.0),
          backgroundColor: AppTheme.borderLight,
          valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
        ),
      ),
    );
  }

  Widget _buildMilestoneNode(
    _GoalMilestone milestone,
    bool isCompleted,
    bool isActive,
  ) {
    final opacity = isCompleted ? 1.0 : (isActive ? 0.8 : 0.35);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Node circle
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted
                ? AppTheme.primary.withValues(alpha: 0.15)
                : AppTheme.surface,
            border: Border.all(
              color: isCompleted
                  ? AppTheme.primary
                  : (isActive ? AppTheme.primary.withValues(alpha: 0.5) : AppTheme.borderLight),
              width: isCompleted ? 2 : 1,
            ),
            boxShadow: isCompleted
                ? [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.2),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              milestone.emoji,
              style: TextStyle(
                fontSize: 18,
                color: Colors.white.withValues(alpha: opacity),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        // Label
        Text(
          '${milestone.days}d',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            fontWeight: isCompleted ? FontWeight.w600 : FontWeight.w400,
            color: isCompleted ? AppTheme.textPrimary : AppTheme.textTertiary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          milestone.label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 9,
            fontWeight: FontWeight.w400,
            color: isCompleted
                ? AppTheme.textSecondary
                : AppTheme.textTertiary.withValues(alpha: 0.6),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _GoalMilestone {
  final int days;
  final String label;
  final String emoji;

  const _GoalMilestone({
    required this.days,
    required this.label,
    required this.emoji,
  });
}
