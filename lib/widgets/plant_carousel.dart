import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/app_theme.dart';
import 'plant_growth_animation.dart';

/// Data class representing a single plant type with its animation assets.
class PlantType {
  final String name;
  final String assetFolder; // e.g., 'assets/animations/plants/tree'

  /// Map of stage number (1–6) to the JSON filename.
  /// Example: {1: 'seed.json', 2: 'sprout.json', 3: 'sapling.json', ...}
  final Map<int, String> stageFiles;

  const PlantType({
    required this.name,
    required this.assetFolder,
    required this.stageFiles,
  });

  int get totalStages => stageFiles.length;

  /// Get the Lottie JSON path for a specific stage (1-indexed).
  /// Falls back to the highest available stage if requested stage doesn't exist.
  String stagePath(int stage) {
    final clamped = stage.clamp(1, 6);
    // Find exact match or the closest lower stage
    final fileName = stageFiles[clamped] ??
        stageFiles[stageFiles.keys.where((k) => k <= clamped).reduce((a, b) => a > b ? a : b)] ??
        stageFiles.values.first;
    return '$assetFolder/$fileName';
  }
}

/// A carousel widget that cycles through multiple plant animations every [cycleDuration].
/// Each plant shows its growth animation, then crossfades to the next plant.
class PlantCarousel extends StatefulWidget {
  /// The current growth stage (1–6), typically linked to the user's streak
  final int growthStage;

  /// How often to switch to the next plant
  final Duration cycleDuration;

  /// The size of the plant area
  final double size;

  /// List of available plant types. If empty, uses built-in custom paint tree.
  final List<PlantType> plants;

  const PlantCarousel({
    super.key,
    required this.growthStage,
    this.cycleDuration = const Duration(seconds: 5),
    this.size = 130,
    this.plants = const [],
  });

  @override
  State<PlantCarousel> createState() => _PlantCarouselState();
}

class _PlantCarouselState extends State<PlantCarousel>
    with SingleTickerProviderStateMixin {
  int _currentPlantIndex = 0;
  Timer? _cycleTimer;
  bool _useLottie = false;

  @override
  void initState() {
    super.initState();
    _useLottie = widget.plants.isNotEmpty;
    _startCycling();
  }

  void _startCycling() {
    _cycleTimer?.cancel();
    if (_useLottie && widget.plants.length > 1) {
      _cycleTimer = Timer.periodic(widget.cycleDuration, (_) {
        if (mounted) {
          setState(() {
            _currentPlantIndex = (_currentPlantIndex + 1) % widget.plants.length;
          });
        }
      });
    }
  }

  @override
  void didUpdateWidget(PlantCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plants.length != widget.plants.length) {
      _useLottie = widget.plants.isNotEmpty;
      _currentPlantIndex = 0;
      _startCycling();
    }
  }

  @override
  void dispose() {
    _cycleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Plant animation area
        SizedBox(
          height: widget.size,
          width: widget.size,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 800),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.85, end: 1.0).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutBack,
                    ),
                  ),
                  child: child,
                ),
              );
            },
            child: _buildCurrentPlant(),
          ),
        ),

        // Dot indicator (only if multiple plants)
        if (_useLottie && widget.plants.length > 1) ...[
          const SizedBox(height: 10),
          _buildDotIndicator(),
        ],

        // Stage label
        const SizedBox(height: 6),
        _buildStageLabel(),
      ],
    );
  }

  Widget _buildCurrentPlant() {
    if (_useLottie) {
      final plant = widget.plants[_currentPlantIndex];
      final assetPath = plant.stagePath(widget.growthStage.clamp(1, plant.totalStages));

      return KeyedSubtree(
        key: ValueKey('${plant.name}_${widget.growthStage}'),
        child: _LottiePlantWidget(
          assetPath: assetPath,
          size: widget.size,
          plantName: plant.name,
        ),
      );
    }

    // Fallback: built-in custom-painted tree
    return KeyedSubtree(
      key: ValueKey('custom_tree_${widget.growthStage}'),
      child: PlantGrowthAnimation(
        stage: widget.growthStage,
        size: widget.size,
      ),
    );
  }

  Widget _buildDotIndicator() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.plants.length, (index) {
        final isActive = index == _currentPlantIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: isActive
                ? AppTheme.primary
                : AppTheme.textTertiary.withValues(alpha: 0.3),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.4),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildStageLabel() {
    final labels = [
      'Seed',
      'Sprouting',
      'Growing',
      'Thriving',
      'Flourishing',
      'Blooming',
    ];

    final stage = widget.growthStage.clamp(1, 6);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: Text(
        labels[stage - 1],
        key: ValueKey(stage),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.primary.withValues(alpha: 0.7),
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

/// Widget that loads and displays a Lottie animation from an asset path.
/// Gracefully falls back to the custom-painted tree if the asset is not found.
class _LottiePlantWidget extends StatelessWidget {
  final String assetPath;
  final double size;
  final String plantName;

  const _LottiePlantWidget({
    required this.assetPath,
    required this.size,
    required this.plantName,
  });

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      repeat: true,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to custom paint if Lottie fails
        return PlantGrowthAnimation(
          stage: 1,
          size: size,
        );
      },
    );
  }
}
