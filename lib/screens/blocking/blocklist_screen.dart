import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/blocked_website.dart';
import '../../models/blocking_schedule.dart';
import '../../services/blocking_service.dart';
import '../../utils/haptic_helper.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/premium_button.dart';
import '../../widgets/ios_screen_time_guide.dart';
import 'add_website_dialog.dart';

class BlocklistScreen extends StatefulWidget {
  const BlocklistScreen({super.key});

  @override
  State<BlocklistScreen> createState() => _BlocklistScreenState();
}

class _BlocklistScreenState extends State<BlocklistScreen> {
  final BlockingService _blockingService = BlockingService();
  List<BlockedWebsite> _websites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWebsites();
  }

  Future<void> _loadWebsites() async {
    setState(() => _isLoading = true);
    final websites = await _blockingService.getBlockedWebsites();
    if (mounted) {
      setState(() {
        _websites = websites;
        _isLoading = false;
      });
    }
  }

  Future<void> _addWebsite() async {
    HapticHelper.medium();
    final result = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => const AddWebsiteDialog(),
    );
    
    if (result == true) {
      await _loadWebsites();
    }
  }

  Future<void> _deleteWebsite(BlockedWebsite website) async {
    HapticHelper.heavy();
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        ),
        title: const Text('Remove from blocklist?'),
        content: Text(
          'Are you sure you want to stop blocking ${website.domain}?',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          AnimatedTextButton(
            text: 'Cancel',
            onPressed: () => Navigator.pop(context, false),
          ),
          PremiumButton(
            text: 'Remove',
            backgroundColor: AppTheme.error,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      await _blockingService.removeBlockedWebsite(website.id);
      await _loadWebsites();
    }
  }

  Future<void> _toggleWebsite(BlockedWebsite website) async {
    HapticHelper.light();
    await _blockingService.toggleWebsiteEnabled(website.id, !website.enabled);
    await _loadWebsites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        title: const Text('Blocked Websites'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () {
            HapticHelper.light();
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: _addWebsite,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _websites.isEmpty
              ? _buildEmptyState()
              : _buildWebsiteList(),
      floatingActionButton: _websites.isNotEmpty 
          ? FloatingActionButton(
              onPressed: _addWebsite,
              backgroundColor: AppTheme.primary,
              child: const Icon(LucideIcons.plus),
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
              ),
              child: const Icon(
                LucideIcons.shield,
                size: 40,
                color: AppTheme.textTertiary,
              ),
            ),
            const SizedBox(height: AppTheme.spacing6),
            Text(
              'No Blocked Websites',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.spacing3),
            Text(
              'Add websites you want to block to protect your focus and well-being',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spacing8),
            PremiumButton(
              text: 'Add Website',
              icon: LucideIcons.plus,
              onPressed: _addWebsite,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebsiteList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacing5),
      itemCount: _websites.length + 1, // +1 for iOS guide
      itemBuilder: (context, index) {
        // Show iOS guide as first item
        if (index == 0) {
          return const IosScreenTimeGuide();
        }
        
        final website = _websites[index - 1]; // Adjust index for websites
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.spacing4),
          child: _WebsiteCard(
            website: website,
            onToggle: () => _toggleWebsite(website),
            onDelete: () => _deleteWebsite(website),
            blockingService: _blockingService,
          ),
        );
      },
    );
  }

}

class _WebsiteCard extends StatelessWidget {
  final BlockedWebsite website;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final BlockingService blockingService;

  const _WebsiteCard({
    required this.website,
    required this.onToggle,
    required this.onDelete,
    required this.blockingService,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedGlassCard(
      onTap: () {}, // No action on tap, actions are on buttons
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: website.enabled
                      ? AppTheme.primary.withValues(alpha: 0.15)
                      : AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                child: Icon(
                  LucideIcons.globe,
                  color: website.enabled
                      ? AppTheme.primary
                      : AppTheme.textTertiary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppTheme.spacing4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      website.domain,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (website.userNote != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        website.userNote!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: AppTheme.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Switch(
                value: website.enabled,
                onChanged: (_) => onToggle(),
                activeThumbColor: AppTheme.primary,
              ),
            ],
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppTheme.spacing3),
            child: Divider(height: 1, color: AppTheme.borderLight),
          ),
          
          Row(
            children: [
              FutureBuilder<List<BlockingSchedule>>(
                future: blockingService.getSchedulesForWebsite(website.id),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  
                  final schedule = snapshot.data!.first;
                  return Row(
                    children: [
                      const Icon(
                        LucideIcons.clock,
                        size: 14,
                        color: AppTheme.textTertiary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getScheduleDescription(schedule),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  );
                },
              ),
              
              const Spacer(),
              
              GestureDetector(
                onTap: onDelete,
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.trash2,
                      size: 14,
                      color: AppTheme.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Remove',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getScheduleDescription(BlockingSchedule schedule) {
    switch (schedule.scheduleType) {
      case ScheduleType.always:
        return 'Always blocked';
      case ScheduleType.workHours:
        return 'Work hours (9-5 M-F)';
      case ScheduleType.sleepTime:
        return 'Sleep time (10pm-7am)';
      case ScheduleType.weekends:
        return 'Weekends';
      case ScheduleType.custom:
        return 'Custom schedule';
    }
  }
}
