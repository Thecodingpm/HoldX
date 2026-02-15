import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/app_state.dart';
import '../../services/database_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<Map<String, dynamic>> _weeklyData = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadWeeklyData();
  }
  
  Future<void> _loadWeeklyData() async {
    final checkIns = await DatabaseService.instance.getCheckIns(days: 7);
    
    final data = <Map<String, dynamic>>[];
    final now = DateTime.now();
    
    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final dayCheckIn = checkIns.where((c) {
        final checkInDate = DateTime(c.date.year, c.date.month, c.date.day);
        return checkInDate.isSameDate(date);
      }).firstOrNull;
      
      final status = dayCheckIn?.dayStatus ?? 'none';
      final successRate = status == 'clean' ? 100.0 
                        : status == 'close_call' ? 75.0
                        : status == 'relapsed' ? 20.0
                        : 0.0;
      
      data.add({
        'day': ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1],
        'rate': successRate,
        'status': status,
      });
    }
    
    if (mounted) {
      setState(() {
        _weeklyData = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Progress',
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          if (_isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final streak = appState.currentStreak;
          final totalDays = streak?.totalCleanDays ?? 0;
          final currentStreak = streak?.currentDays ?? 0;
          final bestStreak = streak?.longestDays ?? 0;
          
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(AppTheme.spacing5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Stats
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Current Streak',
                        value: '$currentStreak',
                        icon: LucideIcons.flame,
                        iconColor: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacing4),
                    Expanded(
                      child: StatCard(
                        title: 'Best Streak',
                        value: '$bestStreak',
                        icon: LucideIcons.trophy,
                        iconColor: AppTheme.warning,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: AppTheme.spacing4),
                
                StatCard(
                  title: 'Total Clean Days',
                  value: '$totalDays',
                  icon: LucideIcons.calendar,
                  iconColor: AppTheme.success,
                ),
                
                const SizedBox(height: AppTheme.spacing8),
                
                // Weekly Chart
                Text(
                  'This Week',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppTheme.spacing4),
                GlassCard(
                  child: AspectRatio(
                    aspectRatio: 1.7,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 100,
                        barTouchData: BarTouchData(
                          enabled: false,
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                if (value < 0 || value >= _weeklyData.length) return const Text('');
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    _weeklyData[value.toInt()]['day'],
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: _weeklyData.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final data = entry.value;
                          final rate = data['rate'] as double;
                          final status = data['status'] as String;
                          
                          Color color = AppTheme.surfaceElevated;
                          if (status == 'clean') {
                            color = AppTheme.success;
                          } else if (status == 'close_call') {
                            color = AppTheme.warning;
                          } else if (status == 'relapsed') {
                            color = AppTheme.error;
                          }
                          
                          return BarChartGroupData(
                            x: idx,
                            barRods: [
                              BarChartRodData(
                                toY: rate == 0 ? 5 : rate, // Show small bar for 0
                                color: color,
                                width: 16,
                                borderRadius: BorderRadius.circular(6),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: 100,
                                  color: AppTheme.surfaceElevated,
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: AppTheme.spacing8),
                
                // Motivation
                _buildMilestoneProgress(currentStreak),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildMilestoneProgress(int currentStreak) {
    // Determine next milestone
    int nextMilestone = 7;
    if (currentStreak >= 7) nextMilestone = 30;
    if (currentStreak >= 30) nextMilestone = 90;
    if (currentStreak >= 90) nextMilestone = 365;
    
    final progress = currentStreak / nextMilestone;
    final remaining = nextMilestone - currentStreak;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Next Milestone',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppTheme.spacing4),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$nextMilestone Days',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    '$remaining days to go',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacing4),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                child: SizedBox(
                  height: 8,
                  child: Stack(
                    children: [
                      Container(color: AppTheme.surfaceElevated),
                      FractionallySizedBox(
                        widthFactor: progress.clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: AppTheme.gradientAccent,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withValues(alpha: 0.4),
                                blurRadius: 8,
                              ),
                            ],
                          ),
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
}

extension DateOnlyCompare on DateTime {
  bool isSameDate(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
}
