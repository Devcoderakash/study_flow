import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/study_provider.dart';
import '../theme/app_palette.dart';
import '../widgets/mindful_art.dart';
import '../widgets/progress_ring.dart';
import '../widgets/subject_card.dart';
import 'subject_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudyProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Progress',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'See how far you\'ve bloomed.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isDark ? AppPalette.darkCard : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppPalette.softShadow(context),
                    ),
                    child: IconButton(
                      tooltip: 'Appearance',
                      onPressed: () => _showThemeSheet(context),
                      icon: Icon(Icons.tune_rounded, size: 20, color: scheme.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Cute Sunrise Progress Hero
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverToBoxAdapter(child: _ProgressHeroCard(provider: provider)),
          ),

          // 3 Pastel Stat Tiles
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: _PastelStatTile(
                      label: 'Done',
                      value: '${provider.doneTopics}',
                      token: AppPalette.mint,
                      icon: Icons.check_circle_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PastelStatTile(
                      label: 'Left',
                      value: '${provider.leftTopics}',
                      token: AppPalette.peach,
                      icon: Icons.hourglass_bottom_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PastelStatTile(
                      label: 'Total',
                      value: '${provider.totalTopics}',
                      token: AppPalette.lavender,
                      icon: Icons.menu_book_rounded,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2 Pastel Count Pills
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: _MiniPillTile(
                      label: 'Subjects',
                      value: '${provider.totalSubjects}',
                      token: AppPalette.butter,
                      icon: Icons.school_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniPillTile(
                      label: 'Units',
                      value: '${provider.totalUnits}',
                      token: AppPalette.sky,
                      icon: Icons.view_module_rounded,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Weekly Activity
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Last 7 Days',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverToBoxAdapter(child: _WeekChart(provider: provider)),
          ),

          // Subject-wise Progress
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Subject-wise Progress',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverToBoxAdapter(child: _SubjectProgressList(provider: provider)),
          ),

          // Next Up
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Next Up',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverToBoxAdapter(child: _NextUpList(provider: provider)),
          ),

          // Recently Completed
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Recently Completed',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            sliver: SliverToBoxAdapter(child: _RecentCompletedList(provider: provider)),
          ),
        ],
      ),
    );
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
                _ThemeOption(
                  label: 'System default',
                  icon: Icons.brightness_auto_rounded,
                  selected: provider.themeMode == ThemeMode.system,
                  onTap: () {
                    provider.setThemeMode(ThemeMode.system);
                    Navigator.pop(context);
                  },
                ),
                _ThemeOption(
                  label: 'Light',
                  icon: Icons.light_mode_rounded,
                  selected: provider.themeMode == ThemeMode.light,
                  onTap: () {
                    provider.setThemeMode(ThemeMode.light);
                    Navigator.pop(context);
                  },
                ),
                _ThemeOption(
                  label: 'Dark',
                  icon: Icons.dark_mode_rounded,
                  selected: provider.themeMode == ThemeMode.dark,
                  onTap: () {
                    provider.setThemeMode(ThemeMode.dark);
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
}

class _ProgressHeroCard extends StatelessWidget {
  final StudyProvider provider;
  const _ProgressHeroCard({required this.provider});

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
                        colors: [Color(0xFF1F3834), Color(0xFF1A2927)],
                      ),
                    ),
                  )
                : const CustomPaint(painter: SunriseHillsPainter()),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: isDark ? 0.1 : 0.7),
                    shape: BoxShape.circle,
                  ),
                  child: ProgressRing(
                    progress: provider.overallProgress,
                    size: 96,
                    strokeWidth: 9,
                    color: isDark ? const Color(0xFF66C7A6) : AppPalette.forestTeal,
                    trackColor: (isDark ? Colors.white : AppPalette.forestTeal)
                        .withValues(alpha: 0.14),
                    child: Text(
                      '${provider.overallPercent}%',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : AppPalette.inkPrimary,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.overallPercent >= 100
                            ? 'All Done! 🎉'
                            : provider.overallPercent >= 50
                                ? 'Halfway There ☀️'
                                : 'Keep Blooming 🌱',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : AppPalette.inkPrimary,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${provider.doneTopics} of ${provider.totalTopics} topics completed across ${provider.totalUnits} units.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? Colors.white70
                                  : AppPalette.inkPrimary.withValues(alpha: 0.78),
                              height: 1.35,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppPalette.forestTeal,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${provider.leftTopics} topics left',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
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

class _PastelStatTile extends StatelessWidget {
  final String label;
  final String value;
  final PastelToken token;
  final IconData icon;

  const _PastelStatTile({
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? token.accent.withValues(alpha: 0.16) : token.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppPalette.softShadow(context),
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDark ? scheme.surface : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: token.accent, size: 19),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : token.deep,
                ),
          ),
          const SizedBox(height: 2),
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

class _MiniPillTile extends StatelessWidget {
  final String label;
  final String value;
  final PastelToken token;
  final IconData icon;

  const _MiniPillTile({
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppPalette.softShadow(context),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDark ? token.accent.withValues(alpha: 0.18) : token.surface,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: token.accent, size: 18),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  final StudyProvider provider;
  const _WeekChart({required this.provider});

  static const List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final days = provider.completedLast7Days();
    final maxCount = days.fold<int>(0, (m, d) => d.count > m ? d.count : m);
    final maxVal = maxCount == 0 ? 1 : maxCount;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppPalette.softShadow(context),
      ),
      child: SizedBox(
        height: 175,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: days.map((day) {
            final label = _weekdays[(day.date.weekday - 1) % 7];
            final barHeight = day.count == 0 ? 8.0 : (day.count / maxVal) * 108.0;
            final isToday = _isSameDay(day.date, DateTime.now());
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (day.count > 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '${day.count}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppPalette.forestTeal,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: barHeight),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return Container(
                          height: value.clamp(8.0, 108.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: day.count == 0
                                ? null
                                : const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Color(0xFF66C7A6), AppPalette.forestTeal],
                                  ),
                            color: day.count == 0 ? scheme.surfaceContainerHighest : null,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: isToday
                          ? BoxDecoration(
                              color: AppPalette.mint.surface,
                              borderRadius: BorderRadius.circular(999),
                            )
                          : null,
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: isToday ? AppPalette.forestTeal : scheme.onSurfaceVariant,
                              fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _SubjectProgressList extends StatelessWidget {
  final StudyProvider provider;
  const _SubjectProgressList({required this.provider});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: provider.subjects.map((subject) {
        final token = subject.token;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppPalette.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: AppPalette.softShadow(context),
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SubjectScreen(subjectKey: subject.key),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? token.accent.withValues(alpha: 0.18)
                                  : token.surface,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              SubjectCard.iconForSubject(subject.key),
                              color: token.accent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  subject.name,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                Text(
                                  '${subject.doneTopics} of ${subject.totalTopics} topics',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? token.accent.withValues(alpha: 0.18)
                                  : token.surface,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${subject.progressPercent}%',
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: isDark ? token.accent : token.deep,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: subject.progress),
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: value,
                              minHeight: 7,
                              backgroundColor: scheme.surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation<Color>(token.accent),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _NextUpList extends StatelessWidget {
  final StudyProvider provider;
  const _NextUpList({required this.provider});

  @override
  Widget build(BuildContext context) {
    final items = provider.nextUpItems();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? AppPalette.darkCard : AppPalette.mint.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'All topics completed! 🎉',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppPalette.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              ListTile(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SubjectScreen(subjectKey: items[i].subject.key),
                  ),
                ),
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: items[i].subject.pastelSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: items[i].subject.pastelDeep,
                    size: 20,
                  ),
                ),
                title: Text(
                  items[i].topic.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                subtitle: Text(
                  '${items[i].subject.name} · ${items[i].unit.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecentCompletedList extends StatelessWidget {
  final StudyProvider provider;
  const _RecentCompletedList({required this.provider});

  @override
  Widget build(BuildContext context) {
    final items = provider.recentlyCompletedTopics(limit: 5);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? AppPalette.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppPalette.softShadow(context),
        ),
        child: Text(
          'No topics completed yet. Check off your first topic!',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppPalette.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              ListTile(
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: items[i].subject.pastelSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    color: items[i].subject.pastelDeep,
                    size: 19,
                  ),
                ),
                title: Text(
                  items[i].topic.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                subtitle: Text(
                  '${items[i].subject.name} · ${items[i].unit.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: selected ? AppPalette.forestTeal : scheme.onSurfaceVariant),
      title: Text(
        label,
        style: TextStyle(fontWeight: selected ? FontWeight.w800 : FontWeight.w500),
      ),
      trailing: selected ? const Icon(Icons.check_circle_rounded, color: AppPalette.forestTeal) : null,
      onTap: onTap,
    );
  }
}
