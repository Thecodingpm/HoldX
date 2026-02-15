import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptic_helper.dart';
import '../services/auth_service.dart';
import '../services/app_state.dart';
import '../widgets/frosted_bottom_nav.dart';
import '../widgets/daily_check_in_popup.dart';
import 'home/home_screen.dart';
import 'community/community_feed_screen.dart';
import 'progress/progress_screen.dart';
import 'auth/auth_screen.dart';

/// Profile tab with user info, settings, and sign out.
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final initial = (user?.displayName ?? user?.email ?? 'U')
        .substring(0, 1)
        .toUpperCase();

    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 32),

              // ── AVATAR WITH GRADIENT RING ──
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.gradientAccent,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Container(
                  margin: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.surfaceElevated,
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Name
              Text(
                user?.displayName ?? 'User',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),

              const SizedBox(height: 4),

              // Email
              Text(
                user?.email ?? '',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
              ),

              const SizedBox(height: 32),

              // ── SETTINGS LIST ──
              _buildSettingsGroup([
                _SettingsTile(
                  icon: LucideIcons.bell,
                  label: 'Notifications',
                  color: AppTheme.info,
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: LucideIcons.lock,
                  label: 'App Lock',
                  color: AppTheme.primary,
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: LucideIcons.shield,
                  label: 'Privacy',
                  color: AppTheme.success,
                  onTap: () {},
                ),
              ]),

              const SizedBox(height: 16),

              _buildSettingsGroup([
                _SettingsTile(
                  icon: LucideIcons.helpCircle,
                  label: 'Help & Support',
                  color: AppTheme.accent,
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: LucideIcons.info,
                  label: 'About HoldX',
                  color: AppTheme.textSecondary,
                  onTap: () {},
                ),
              ]),

              const SizedBox(height: 24),

              // ── SIGN OUT ──
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await AuthService().signOut();
                    if (!context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const AuthScreen()),
                      (_) => false,
                    );
                  },
                  icon: const Icon(LucideIcons.logOut, size: 18, color: AppTheme.error),
                  label: const Text(
                    'Sign Out',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      color: AppTheme.error,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppTheme.error.withValues(alpha: 0.3)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // App version
              const Text(
                'HoldX v1.0.0',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: AppTheme.textTertiary,
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(List<_SettingsTile> tiles) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        children: [
          for (int i = 0; i < tiles.length; i++) ...[
            tiles[i],
            if (i < tiles.length - 1)
              Divider(
                height: 1,
                indent: 56,
                color: AppTheme.borderLight,
              ),
          ],
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: AppTheme.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Main shell with persistent bottom navigation.
/// Uses IndexedStack to keep all tab states alive.
/// Shows daily check-in popup if user hasn't checked in today.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    HomeScreen(),
    CommunityFeedScreen(),
    ProgressScreen(),
    _ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    // Show daily check-in popup after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showCheckInPopupIfNeeded();
    });
  }

  void _showCheckInPopupIfNeeded() {
    final appState = context.read<AppState>();
    if (!appState.hasCheckedInToday && !appState.isLoading) {
      DailyCheckInPopup.show(
        context,
        onYes: () {
          appState.quickCheckIn(true);
        },
        onNo: () {
          appState.quickCheckIn(false);
        },
      );
    }
  }

  void _onNavTap(int index) {
    HapticHelper.light();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: FrostedBottomNav(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
