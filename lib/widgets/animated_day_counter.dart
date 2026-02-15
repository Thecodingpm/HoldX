import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_theme.dart';

/// Animated day counter with smooth rolling digit animation
class AnimatedDayCounter extends StatefulWidget {
  final int days;
  final String? subtitle;
  final double fontSize;

  const AnimatedDayCounter({
    super.key,
    required this.days,
    this.subtitle,
    this.fontSize = 76,
  });

  @override
  State<AnimatedDayCounter> createState() => _AnimatedDayCounterState();
}

class _AnimatedDayCounterState extends State<AnimatedDayCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  int? _previousDays;

  @override
  void initState() {
    super.initState();
    _previousDays = widget.days;
    _controller = AnimationController(
      vsync: this,
      duration: AppTheme.durationSlow,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void didUpdateWidget(AnimatedDayCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.days != widget.days) {
      _previousDays = oldWidget.days;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Animated number with rolling effect
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _controller.isAnimating ? _scaleAnimation.value : 1.0,
              child: Opacity(
                opacity: _controller.isAnimating ? _fadeAnimation.value : 1.0,
                child: child,
              ),
            );
          },
          child: TweenAnimationBuilder<int>(
            duration: AppTheme.durationSlow,
            tween: IntTween(
              begin: _previousDays ?? widget.days,
              end: widget.days,
            ),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return ShaderMask(
                shaderCallback: (bounds) {
                  return LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.primary,
                      AppTheme.accent,
                    ],
                  ).createShader(bounds);
                },
                child: Text(
                  '${value}D',
                  style: TextStyle(
                    fontSize: widget.fontSize,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -2,
                    height: 1.0,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),
        ),
        
        // Subtitle with smooth transition
        if (widget.subtitle != null) ...[
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: AppTheme.durationNormal,
            child: Text(
              widget.subtitle!,
              key: ValueKey(widget.subtitle),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Compact day counter for smaller spaces
class CompactDayCounter extends StatelessWidget {
  final int days;

  const CompactDayCounter({
    super.key,
    required this.days,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacing4,
        vertical: AppTheme.spacing2,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.accent],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            LucideIcons.flame,
            size: 18,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          TweenAnimationBuilder<int>(
            duration: AppTheme.durationSlow,
            tween: IntTween(begin: 0, end: days),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Text(
                '$value ${value == 1 ? 'Day' : 'Days'}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
