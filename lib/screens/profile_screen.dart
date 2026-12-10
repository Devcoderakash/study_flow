import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/student_profile.dart';
import '../providers/study_provider.dart';
import '../theme/app_palette.dart';
import '../widgets/mindful_art.dart';
import '../widgets/progress_ring.dart';
import '../widgets/subject_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudyProvider>();
    final scheme = Theme.of(context).colorScheme;
    const profile = StudentProfile.akash;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your personal study space.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 18),

                  // Illustrated Pastel Profile Hero Card
                  _ProfileHeroCard(profile: profile, provider: provider),
                  const SizedBox(height: 14),

                  // 3 Pastel Quick Stats
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileStatPill(
                          label: 'Subjects',
                          value: '${provider.totalSubjects}',
                          token: AppPalette.lavender,
                          icon: Icons.school_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ProfileStatPill(
                          label: 'Done',
                          value: '${provider.doneTopics}',
                          token: AppPalette.mint,
                          icon: Icons.check_circle_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ProfileStatPill(
                          label: 'Left',
                          value: '${provider.leftTopics}',
                          token: AppPalette.peach,
                          icon: Icons.hourglass_bottom_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Subject Completion',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _SubjectOverview(provider: provider),
                  const SizedBox(height: 24),

                  Text(
                    'Preferences',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  const _SettingsCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeroCard extends StatelessWidget {
  final StudentProfile profile;
  final StudyProvider provider;

  const _ProfileHeroCard({required this.profile, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: AppPalette.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: isDark
                ? Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF282B3E), Color(0xFF1C2D2B)],
                      ),
                    ),
                  )
                : const CustomPaint(painter: SunriseHillsPainter(warmVariant: true)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: AppPalette.forestTeal.withValues(alpha: 0.16),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const CircleAvatar(
                    radius: 34,
                    backgroundImage: AssetImage('assets/images/profile.jpg'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : AppPalette.inkPrimary,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Enrollment No. ${profile.enrollmentNumber}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? Colors.white70
                                  : AppPalette.inkPrimary.withValues(alpha: 0.78),
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppPalette.forestTeal,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${provider.overallPercent}% syllabus complete',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ProgressRing(
                  progress: provider.overallProgress,
                  size: 54,
                  strokeWidth: 5.5,
                  color: isDark ? const Color(0xFF66C7A6) : AppPalette.forestTeal,
                  trackColor: (isDark ? Colors.white : AppPalette.forestTeal)
                      .withValues(alpha: 0.16),
                  child: Text(
                    '${provider.overallPercent}%',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : AppPalette.inkPrimary,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatPill extends StatelessWidget {
  final String label;
  final String value;
  final PastelToken token;
  final IconData icon;

  const _ProfileStatPill({
    required this.label,
    required this.value,
    required this.token,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? token.accent.withValues(alpha: 0.16) : token.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppPalette.softShadow(context),
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isDark ? scheme.surface : Colors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: token.accent, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : token.deep,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _SubjectOverview extends StatelessWidget {
  final StudyProvider provider;
  const _SubjectOverview({required this.provider});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppPalette.softShadow(context),
      ),
      child: Column(
        children: [
          for (var i = 0; i < provider.subjects.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            Builder(
              builder: (context) {
                final s = provider.subjects[i];
                final token = s.token;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: isDark
                                ? token.accent.withValues(alpha: 0.18)
                                : token.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            SubjectCard.iconForSubject(s.key),
                            color: token.accent,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.name,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDark
                                ? token.accent.withValues(alpha: 0.18)
                                : token.surface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${s.progressPercent}%',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? token.accent : token.deep,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: s.progress,
                        minHeight: 7,
                        backgroundColor: scheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(token.accent),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final provider = context.watch<StudyProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppPalette.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppPalette.lavender.accent.withValues(alpha: 0.18)
                      : AppPalette.lavender.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.palette_outlined,
                  color: AppPalette.lavender.accent,
                  size: 20,
                ),
              ),
              title: const Text(
                'Appearance',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(_themeLabel(provider.themeMode)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showThemeSheet(context),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppPalette.peach.accent.withValues(alpha: 0.18)
                      : AppPalette.peach.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.restart_alt_rounded,
                  color: scheme.error,
                  size: 20,
                ),
              ),
              title: Text(
                'Reset progress',
                style: TextStyle(color: scheme.error, fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Clear all ticks and completion history'),
              onTap: () => _confirmReset(context),
            ),
          ],
        ),
      ),
    );
  }

  static String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System default';
    }
  }

  void _showThemeSheet(BuildContext context) {
    final provider = context.read<StudyProvider>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Choose light, dark, or system theme'),
                ),
                for (final mode in ThemeMode.values)
                  ListTile(
                    leading: Icon(
                      mode == ThemeMode.light
                          ? Icons.light_mode_rounded
                          : mode == ThemeMode.dark
                              ? Icons.dark_mode_rounded
                              : Icons.brightness_auto_rounded,
                      color: provider.themeMode == mode ? AppPalette.forestTeal : null,
                    ),
                    title: Text(
                      _themeLabel(mode),
                      style: TextStyle(
                        fontWeight: provider.themeMode == mode ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                    trailing: provider.themeMode == mode
                        ? const Icon(Icons.check_circle_rounded, color: AppPalette.forestTeal)
                        : null,
                    onTap: () {
                      provider.setThemeMode(mode);
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final provider = context.read<StudyProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reset progress?'),
          content: const Text('This will clear all topic and subtopic ticks. Your syllabus will remain.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await provider.resetProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Progress reset')),
        );
      }
    }
  }
}
