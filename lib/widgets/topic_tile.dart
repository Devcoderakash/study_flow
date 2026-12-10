import 'package:flutter/material.dart';
import '../models/topic.dart';

class TopicTile extends StatefulWidget {
  final Topic topic;
  final Color accent;
  final ValueChanged<bool?> onTopicChanged;
  final void Function(String subtopicId, bool? value) onSubtopicChanged;

  const TopicTile({
    super.key,
    required this.topic,
    required this.accent,
    required this.onTopicChanged,
    required this.onSubtopicChanged,
  });

  @override
  State<TopicTile> createState() => _TopicTileState();
}

class _TopicTileState extends State<TopicTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final topic = widget.topic;
    final scheme = Theme.of(context).colorScheme;
    final done = topic.isDone;
    final titleStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: done ? scheme.onSurfaceVariant.withValues(alpha: 0.7) : scheme.onSurface,
          decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
          decorationColor: scheme.onSurfaceVariant.withValues(alpha: 0.6),
          height: 1.35,
        );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: done ? widget.accent.withValues(alpha: 0.04) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxListTile(
            value: done,
            onChanged: widget.onTopicChanged,
            activeColor: widget.accent,
            checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            visualDensity: VisualDensity.standard,
            title: Text(topic.title, style: titleStyle),
            subtitle: topic.hasSubtopics
                ? Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _SubtopicChip(
                        done: topic.doneSubtopicsCount,
                        total: topic.subtopics.length,
                        expanded: _expanded,
                        accent: widget.accent,
                        onTap: () => setState(() => _expanded = !_expanded),
                      ),
                    ),
                  )
                : null,
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: topic.hasSubtopics ? _buildSubtopics(context) : const SizedBox.shrink(),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
            sizeCurve: Curves.easeOut,
          ),
        ],
      ),
    );
  }

  Widget _buildSubtopics(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 28, right: 8, bottom: 10),
      child: Column(
        children: widget.topic.subtopics.map((sub) {
          return CheckboxListTile(
            value: sub.done,
            onChanged: (v) => widget.onSubtopicChanged(sub.id, v),
            activeColor: widget.accent,
            checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            visualDensity: const VisualDensity(horizontal: -1, vertical: -2),
            dense: true,
            title: Text(
              sub.title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: sub.done ? scheme.onSurfaceVariant.withValues(alpha: 0.7) : scheme.onSurfaceVariant,
                    decoration: sub.done ? TextDecoration.lineThrough : TextDecoration.none,
                  ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SubtopicChip extends StatelessWidget {
  final int done;
  final int total;
  final bool expanded;
  final Color accent;
  final VoidCallback onTap;

  const _SubtopicChip({
    required this.done,
    required this.total,
    required this.expanded,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedRotation(
              turns: expanded ? 0.25 : 0,
              duration: const Duration(milliseconds: 180),
              child: Icon(Icons.chevron_right_rounded, size: 16, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(width: 4),
            Text(
              '$done/$total subtopics',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
