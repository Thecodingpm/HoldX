import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MotivationSlider extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const MotivationSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<MotivationSlider> createState() => _MotivationSliderState();
}

class _MotivationSliderState extends State<MotivationSlider> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Value display
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppTheme.gradientAccent,
            shape: BoxShape.circle,
            boxShadow: AppTheme.glowShadow(
              AppTheme.primary,
              intensity: 0.3,
            ),
          ),
          child: Center(
            child: Text(
              widget.value.toString(),
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spacing8),
        
        // Slider
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 16,
            ),
            overlayShape: const RoundSliderOverlayShape(
              overlayRadius: 28,
            ),
            activeTrackColor: AppTheme.primary,
            inactiveTrackColor: AppTheme.surfaceElevated,
            thumbColor: Colors.white,
            overlayColor: AppTheme.primary.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: widget.value.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: (value) {
              widget.onChanged(value.toInt());
            },
          ),
        ),
        
        // Labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Low',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textTertiary,
                    ),
              ),
              Text(
                'Medium',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textTertiary,
                    ),
              ),
              Text(
                'High',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textTertiary,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
