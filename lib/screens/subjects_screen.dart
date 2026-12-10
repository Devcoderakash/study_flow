import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/subject.dart';
import '../providers/study_provider.dart';
import '../theme/app_palette.dart';
import '../widgets/mindful_art.dart';
import '../widgets/subject_card.dart';
import 'subject_screen.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedKey; // null = All

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudyProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nextUp = provider.nextUpItems();

    final filteredSubjects = provider.subjects.where((s) {
      if (_selectedKey != null && s.key != _selectedKey) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      if (s.name.toLowerCase().contains(q) || s.key.toLowerCase().contains(q)) {
        return true;
      }
      return s.units.any(
        (u) =>
            u.title.toLowerCase().contains(q) ||
            u.topics.any((t) => t.title.toLowerCase().contains(q)),
      );
    }).toList();

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explore',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                  ),
                  const SizedBox(height: 14),

                  // Rounded Pill Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppPalette.darkPillBg : AppPalette.softPillBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      decoration: InputDecoration(
                        hintText: 'Search subjects, units, or topics...',
                        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: scheme.onSurfaceVariant,
                          size: 20,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Pastel Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterPill(
                          label: 'All',
                          selected: _selectedKey == null,
                          bgColor: isDark ? AppPalette.darkCard : Colors.white,
                          onTap: () => setState(() => _selectedKey = null),
                        ),
                        for (final s in provider.subjects) ...[
                          const SizedBox(width: 8),
                          _FilterPill(
                            label: s.key.toUpperCase(),
                            selected: _selectedKey == s.key,
                            bgColor: isDark
                                ? s.accent.withValues(alpha: 0.18)
                                : s.pastelSurface,
                            onTap: () => setState(() {
                              _selectedKey = _selectedKey == s.key ? null : s.key;
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Featured Card (Next Up) when not searching
                  if (_query.isEmpty && nextUp.isNotEmpty) ...[
                    _FeaturedBanner(
                      item: nextUp.first,
                      onTap: () => _openSubject(context, nextUp.first.subject.key),
                    ),
                    const SizedBox(height: 22),
                  ],

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _query.isEmpty ? 'Your Subjects' : 'Matching Subjects',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        '${filteredSubjects.length} found',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Popular-Sessions Style Subject List
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            sliver: filteredSubjects.isEmpty
                ? SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDark ? AppPalette.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: AppPalette.softShadow(context),
                      ),
                      child: Center(
                        child: Text(
                          'No matching subjects or topics found.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final subject = filteredSubjects[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == filteredSubjects.length - 1 ? 0 : 12,
                          ),
                          child: _SubjectRowCard(
                            subject: subject,
                            onTap: () => _openSubject(context, subject.key),
                          ),
                        );
                      },
                      childCount: filteredSubjects.length,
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

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color bgColor;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? AppPalette.forestTeal : bgColor,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? Colors.white : scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedBanner extends StatelessWidget {
  final NextUpItem item;
  final VoidCallback onTap;

  const _FeaturedBanner({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppPalette.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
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
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.85),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: Color(0xFFE3AE36),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Up Next',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: isDark ? Colors.white : AppPalette.inkPrimary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item.topic.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                  color: isDark ? Colors.white : AppPalette.inkPrimary,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${item.subject.name} · ${item.unit.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: isDark
                                      ? Colors.white70
                                      : AppPalette.inkPrimary.withValues(alpha: 0.78),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: AppPalette.forestTeal,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectRowCard extends StatelessWidget {
  final Subject subject;
  final VoidCallback onTap;

  const _SubjectRowCard({required this.subject, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final token = subject.token;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCard : Colors.white,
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
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isDark
                        ? token.accent.withValues(alpha: 0.18)
                        : token.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    SubjectCard.iconForSubject(subject.key),
                    color: token.accent,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(
                            Icons.layers_outlined,
                            size: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${subject.totalUnits} units',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(width: 10),
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 14,
                            color: token.accent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${subject.doneTopics}/${subject.totalTopics} (${subject.progressPercent}%)',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppPalette.forestTeal,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
