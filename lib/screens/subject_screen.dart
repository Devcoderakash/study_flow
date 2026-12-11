import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/subject.dart';
import '../models/unit.dart';
import '../providers/study_provider.dart';
import '../theme/app_palette.dart';
import '../widgets/progress_ring.dart';
import '../widgets/subject_card.dart';
import '../widgets/topic_tile.dart';

class SubjectScreen extends StatelessWidget {
  final String subjectKey;
  const SubjectScreen({super.key, required this.subjectKey});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudyProvider>();
    final subject = provider.subjects.where((s) => s.key == subjectKey).firstOrNull;

    if (subject == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Subject not found')),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final token = subject.token;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 235,
            backgroundColor: isDark ? AppPalette.darkCard : token.surface,
            surfaceTintColor: Colors.transparent,
            leadingWidth: 64,
            leading: Center(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark ? AppPalette.darkBg : Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: AppPalette.softShadow(context),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
            title: Text(
              subject.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _SubjectWavePainter(
                      surface: isDark ? AppPalette.darkCard : token.surface,
                      accent: token.accent,
                      isDark: isDark,
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 68, 20, 18),
                      child: _SubjectHeader(subject: subject),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Cute Summary Strip
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  _SummaryChip(
                    label: '${subject.totalUnits} Units',
                    color: isDark ? token.accent.withValues(alpha: 0.18) : token.surface,
                    textColor: isDark ? Colors.white : token.deep,
                    icon: Icons.layers_rounded,
                  ),
                  const SizedBox(width: 8),
                  _SummaryChip(
                    label: '${subject.doneTopics} Done',
                    color: isDark ? AppPalette.mint.accent.withValues(alpha: 0.18) : AppPalette.mint.surface,
                    textColor: isDark ? Colors.white : AppPalette.mint.deep,
                    icon: Icons.check_circle_rounded,
                  ),
                  const SizedBox(width: 8),
                  _SummaryChip(
                    label: '${subject.leftTopics} Left',
                    color: isDark ? AppPalette.peach.accent.withValues(alpha: 0.18) : AppPalette.peach.surface,
                    textColor: isDark ? Colors.white : AppPalette.peach.deep,
                    icon: Icons.hourglass_bottom_rounded,
                  ),
                ],
              ),
            ),
          ),

          // Unit Cards
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final unit = subject.units[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: index == subject.units.length - 1 ? 0 : 12),
                    child: _UnitCard(subject: subject, unit: unit, unitIndex: index + 1),
                  );
                },
                childCount: subject.units.length,
              ),
            ),
          ),
        ],
          ),
        ),
      ),
    );
  }
}

class _SubjectWavePainter extends CustomPainter {
  final Color surface;
  final Color accent;
  final bool isDark;

  const _SubjectWavePainter({
    required this.surface,
    required this.accent,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = surface);

    final wave1 = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.56, size.width * 0.68, size.height * 0.74)
      ..quadraticBezierTo(size.width * 0.88, size.height * 0.85, size.width, size.height * 0.65)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      wave1,
      Paint()..color = accent.withValues(alpha: isDark ? 0.10 : 0.12),
    );

    final circlePaint = Paint()..color = accent.withValues(alpha: isDark ? 0.12 : 0.14);
    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.25), 48, circlePaint);
  }

  @override
  bool shouldRepaint(covariant _SubjectWavePainter oldDelegate) =>
      oldDelegate.surface != surface || oldDelegate.accent != accent || oldDelegate.isDark != isDark;
}

class _SubjectHeader extends StatelessWidget {
  final Subject subject;
  const _SubjectHeader({required this.subject});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final token = subject.token;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark ? AppPalette.darkBg : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: AppPalette.softShadow(context),
                    ),
                    child: Icon(
                      SubjectCard.iconForSubject(subject.key),
                      color: token.accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Hero(
                      tag: 'subject-name-${subject.key}',
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          subject.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                height: 1.15,
                              ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${subject.doneTopics} of ${subject.totalTopics} topics done · ${subject.leftTopics} left',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 10),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: subject.progress),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      backgroundColor: (isDark ? Colors.white : token.deep).withValues(alpha: 0.14),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark ? token.accent : token.deep,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: (isDark ? AppPalette.darkBg : Colors.white).withValues(alpha: 0.78),
            shape: BoxShape.circle,
          ),
          child: ProgressRing(
            progress: subject.progress,
            size: 84,
            strokeWidth: 8,
            color: isDark ? token.accent : token.deep,
            trackColor: (isDark ? Colors.white : token.deep).withValues(alpha: 0.14),
            child: Text(
              '${subject.progressPercent}%',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : token.deep,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final IconData icon;

  const _SummaryChip({
    required this.label,
    required this.color,
    required this.textColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: textColor),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  final Subject subject;
  final Unit unit;
  final int unitIndex;

  const _UnitCard({
    required this.subject,
    required this.unit,
    required this.unitIndex,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final token = subject.token;
    final pct = unit.progressPercent;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppPalette.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isDark ? token.accent.withValues(alpha: 0.18) : token.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'U$unitIndex',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: isDark ? token.accent : token.deep,
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  unit.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? token.accent.withValues(alpha: 0.18) : token.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$pct%',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark ? token.accent : token.deep,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8, right: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${unit.doneTopics} of ${unit.totalTopics} topics completed',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: unit.progress),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: scheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(token.accent),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          children: [
            const Divider(height: 1),
            const SizedBox(height: 4),
            ...unit.topics.map((topic) {
              return TopicTile(
                topic: topic,
                accent: isDark ? token.accent : token.deep,
                onTopicChanged: (_) {
                  context.read<StudyProvider>().toggleTopic(
                        subject.key,
                        unit.idPrefix,
                        topic.id,
                      );
                },
                onSubtopicChanged: (subtopicId, _) {
                  context.read<StudyProvider>().toggleSubtopic(
                        subject.key,
                        unit.idPrefix,
                        topic.id,
                        subtopicId,
                      );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
