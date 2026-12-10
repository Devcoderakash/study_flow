import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/student_profile.dart';
import '../providers/study_provider.dart';
import '../theme/app_palette.dart';
import '../widgets/mindful_art.dart';
import '../widgets/subject_card.dart';
import 'subject_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onOpenSubjects;
  final VoidCallback? onOpenProgress;
  final VoidCallback? onOpenProfile;

  const HomeScreen({
    super.key,
    this.onOpenSubjects,
    this.onOpenProgress,
    this.onOpenProfile,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  StudyMood? _selectedMood;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  String _moodTip(StudyMood mood) {
    switch (mood) {
      case StudyMood.great:
        return 'Awesome energy! Great time to tackle a tricky unit.';
      case StudyMood.good:
        return 'Steady focus — pick 2 topics and cruise through them.';
      case StudyMood.okay:
        return 'Start small with one short subtopic to build momentum.';
      case StudyMood.low:
        return 'Be gentle today — review a familiar topic at your own pace.';
      case StudyMood.tired:
        return 'Take a short break, hydrate, and do just 1 light check-off.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudyProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const profile = StudentProfile.akash;
    final nextUp = provider.nextUpItems();
    final recent = provider.recentlyCompletedTopics(limit: 4);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Brand Row
                  Row(
                    children: [
                      const MindfulBrandMark(size: 30),
                      const SizedBox(width: 8),
                      Text(
                        'StudyFlow',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: widget.onOpenProfile,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppPalette.forestTeal.withValues(alpha: 0.25),
                              width: 1.5,
                            ),
                          ),
                          child: const CircleAvatar(
                            radius: 19,
                            backgroundImage: AssetImage('assets/images/profile.jpg'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isDark ? AppPalette.darkCard : Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: AppPalette.softShadow(context),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'Toggle theme',
                          onPressed: () {
                            final next = isDark ? ThemeMode.light : ThemeMode.dark;
                            context.read<StudyProvider>().setThemeMode(next);
                          },
                          icon: Icon(
                            isDark ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
                            size: 20,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'A calmer mind,\na sharper syllabus.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.3,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 18),

                  // Sunrise Pastel Hero Card
                  _SunriseHeroCard(
                    greeting: _greeting(),
                    firstName: profile.name.split(' ').first,
                    provider: provider,
                    nextUp: nextUp,
                    onStart: () {
                      if (nextUp.isNotEmpty) {
                        _openSubject(context, nextUp.first.subject.key);
                      } else {
                        widget.onOpenSubjects?.call();
                      }
                    },
                  ),
                  const SizedBox(height: 24),

                  // Mood / Energy Check-in
                  Text(
                    'How are you feeling today?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 14),
                  _MoodRow(
                    selected: _selectedMood,
                    onSelect: (mood) => setState(() {
                      _selectedMood = _selectedMood == mood ? null : mood;
                    }),
                  ),
                  if (_selectedMood != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isDark ? AppPalette.darkCard : AppPalette.mint.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.spa_rounded,
                            size: 18,
                            color: isDark ? scheme.primary : AppPalette.forestTeal,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _moodTip(_selectedMood!),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isDark ? scheme.onSurface : AppPalette.forestTeal,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Quick Access Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Quick Access',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      GestureDetector(
                        onTap: widget.onOpenSubjects,
                        child: Row(
                          children: [
                            Text(
                              'See All',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.arrow_forward_rounded, size: 16, color: scheme.onSurfaceVariant),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 2-Column Pastel Quick Access Cards
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAccessCard(
                          token: AppPalette.lavender,
                          icon: Icons.play_lesson_rounded,
                          title: 'Continue\nStudying',
                          subtitle: nextUp.isNotEmpty
                              ? nextUp.first.topic.title
                              : 'All topics done!',
                          onTap: () {
                            if (nextUp.isNotEmpty) {
                              _openSubject(context, nextUp.first.subject.key);
                            } else {
                              widget.onOpenSubjects?.call();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickAccessCard(
                          token: AppPalette.mint,
                          icon: Icons.eco_rounded,
                          title: 'Syllabus\nProgress',
                          subtitle: '${provider.doneTopics}/${provider.totalTopics} topics',
                          onTap: () => widget.onOpenProgress?.call(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),

                  // Your Subjects Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Your Subjects',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        '${provider.subjects.length} subjects · ${provider.totalUnits} units',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),

          // Subjects Grid / List
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.crossAxisExtent;
                final crossAxisCount = width >= 900 ? 3 : (width >= 600 ? 2 : 1);
                if (crossAxisCount == 1) {
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final subject = provider.subjects[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == provider.subjects.length - 1 ? 0 : 14,
                          ),
                          child: SizedBox(
                            height: 174,
                            child: SubjectCard(
                              subject: subject,
                              onTap: () => _openSubject(context, subject.key),
                            ),
                          ),
                        );
                      },
                      childCount: provider.subjects.length,
                    ),
                  );
                }
                return SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 184,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final subject = provider.subjects[index];
                      return SubjectCard(
                        subject: subject,
                        onTap: () => _openSubject(context, subject.key),
                      );
                    },
                    childCount: provider.subjects.length,
                  ),
                );
              },
            ),
          ),

          // Recently Studied
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recently Studied',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _RecentList(items: recent),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openSubject(BuildContext context, String subjectKey) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SubjectScreen(subjectKey: subjectKey)),
    );
  }
}

class _SunriseHeroCard extends StatelessWidget {
  final String greeting;
  final String firstName;
  final StudyProvider provider;
  final List<NextUpItem> nextUp;
  final VoidCallback onStart;

  const _SunriseHeroCard({
    required this.greeting,
    required this.firstName,
    required this.provider,
    required this.nextUp,
    required this.onStart,
  });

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isDark ? Colors.white70 : AppPalette.inkPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$firstName ☀️',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: isDark ? Colors.white : AppPalette.inkPrimary,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${provider.overallPercent}% syllabus complete.\n${provider.leftTopics} topics left — you\'re doing great.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? Colors.white70
                            : AppPalette.inkPrimary.withValues(alpha: 0.78),
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 18),
                Material(
                  color: AppPalette.forestTeal,
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    onTap: onStart,
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              size: 16,
                              color: AppPalette.forestTeal,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            nextUp.isNotEmpty ? 'Continue Studying' : 'Browse Syllabus',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ],
                      ),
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

class _MoodRow extends StatelessWidget {
  final StudyMood? selected;
  final ValueChanged<StudyMood> onSelect;

  const _MoodRow({required this.selected, required this.onSelect});

  static const _items = <(StudyMood, String)>[
    (StudyMood.great, 'Great'),
    (StudyMood.good, 'Good'),
    (StudyMood.okay, 'Okay'),
    (StudyMood.low, 'Low'),
    (StudyMood.tired, 'Tired'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: _items.map((entry) {
        final mood = entry.$1;
        final label = entry.$2;
        final isSelected = selected == mood;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: GestureDetector(
              onTap: () => onSelect(mood),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isDark ? AppPalette.darkCard : Colors.white)
                      : (isDark
                          ? AppPalette.darkCard.withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.72)),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: isSelected ? AppPalette.softShadow(context) : null,
                ),
                child: Column(
                  children: [
                    MoodFaceBadge(mood: mood, size: 40, selected: isSelected),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected ? scheme.onSurface : scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  final PastelToken token;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAccessCard({
    required this.token,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? token.accent.withValues(alpha: 0.16) : token.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppPalette.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isDark ? scheme.surface : Colors.white,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: token.accent, size: 22),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: isDark ? scheme.onSurface : token.deep,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentList extends StatelessWidget {
  final List<RecentCompletion> items;
  const _RecentList({required this.items});

  @override
  Widget build(BuildContext context) {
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
          'No topics completed yet. Check off your first topic to see it here.',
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
                  Icons.check_rounded,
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
    );
  }
}
