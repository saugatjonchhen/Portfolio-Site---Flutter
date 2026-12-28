import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/utils/month_range.dart';
import '../../data/models/experience.dart';
import 'tappable.dart';

/// One bar per job, drawn from each job's `duration` in experience.json.
class CareerChart extends StatelessWidget {
  const CareerChart({
    super.key,
    required this.jobs,
    required this.current,
    required this.onSelect,
    required this.now,
  });

  final List<Experience> jobs;
  final int current;
  final ValueChanged<int> onSelect;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final ranges = [for (final job in jobs) parseMonthRange(job.duration, now)];
    final readable = ranges.nonNulls;
    if (readable.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final start = readable.map((r) => r.start).reduce(min);
    final end = readable.map((r) => r.end).reduce(max);
    final thisMonth = now.year * 12 + now.month;
    final middleYear = ((start + end) / 24).round();
    final job = jobs[current];

    return LayoutBuilder(builder: (context, box) {
      final month = box.maxWidth / (end - start);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${job.shortName}, ${shortDates(job.duration).join(' – ')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  theme.textTheme.bodySmall!.copyWith(color: colors.onSurface)),
          const SizedBox(height: 6),
          for (final (i, range) in ranges.indexed)
            Tappable(
              label: '${jobs[i].shortName}, ${jobs[i].duration}',
              onTap: () => onSelect(i),
              builder: (hovered) => SizedBox(
                height: 16,
                child: Stack(children: [
                  Positioned(
                      left: 0,
                      right: 0,
                      top: 8,
                      height: 1,
                      child: ColoredBox(color: colors.outlineVariant)),
                  if (range != null)
                    Positioned(
                      key: ValueKey('bar-$i'),
                      left: (range.start - start) * month,
                      width: (range.end - range.start) * month,
                      top: 4,
                      height: 9,
                      child: ColoredBox(
                          color: i == current || hovered
                              ? colors.primary
                              : colors.outline),
                    ),
                ]),
              ),
            ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            height: 22,
            child: Stack(children: [
              Text('${start ~/ 12}', style: theme.textTheme.bodySmall),
              // Only when there is room between the two ends.
              if (end - start >= 48)
                Positioned(
                    left: (middleYear * 12 - start) * month,
                    child:
                        Text('$middleYear', style: theme.textTheme.bodySmall)),
              Positioned(
                  right: 0,
                  child: Text(end >= thisMonth ? 'Now' : '${(end - 1) ~/ 12}',
                      style: theme.textTheme.bodySmall)),
            ]),
          ),
        ],
      );
    });
  }
}
