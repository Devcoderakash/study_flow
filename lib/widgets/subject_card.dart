import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../theme/app_palette.dart';
import 'progress_ring.dart';

class SubjectCard extends StatelessWidget {
  final Subject subject;
  final VoidCallback onTap;

  const SubjectCard({super.key, required this.subject, required this.onTap});

  static IconData iconForSubject(String key) {
    switch (key.toLowerCase()) {
      case 'toc':
        return Icons.hub_rounded;
      case 'iwt':
        return Icons.language_rounded;
      case 'mis':
        return Icons.analytics_rounded;
      case 'ml':
        return Icons.psychology_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final token = subject.token;
    final cardSurface = isDark
        ? token.accent.withValues(alpha: 0.14)
        : token.surface;

    return Container(
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppPalette.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: isDark ? scheme.surface : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        iconForSubject(subject.key),
                        color: token.accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Hero(
                            tag: 'subject-name-${subject.key}',
                            flightShuttleBuilder: (flightContext, animation, direction, fromContext, toContext) {
                              return Material(
                                color: Colors.transparent,
                                child: toContext.widget,
                              );
                            },
                            child: Material(
                              color: Colors.transparent,
                              child: Text(
                                subject.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${subject.totalUnits} units · ${subject.totalTopics} topics',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ProgressRing(
                      progress: subject.progress,
                      size: 52,
                      strokeWidth: 5,
                      color: isDark ? token.accent : token.deep,
                      trackColor: (isDark ? Colors.white : token.deep).withValues(alpha: 0.12),
                      child: Text(
                        '${subject.progressPercent}%',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isDark ? scheme.onSurface : token.deep,
                            ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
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
                        backgroundColor: (isDark ? Colors.white : token.deep).withValues(alpha: 0.12),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDark ? token.accent : token.deep,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${subject.doneTopics} of ${subject.totalTopics} done',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark ? scheme.onSurfaceVariant : token.deep,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isDark ? scheme.surface : Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: isDark ? scheme.onSurface : token.deep,
                      ),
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
