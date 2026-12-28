import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/project.dart';

/// Side margin of every page.
double pageMargin(double width) => (width * 0.04).clamp(20, 56);

extension ScaledText on TextStyle {
  /// Large titles track tighter as they grow.
  TextStyle scaledTo(double size) =>
      copyWith(fontSize: size, letterSpacing: -0.03 * size);
}

/// Text announced as a heading by screen readers.
class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, required this.level, this.style});

  final String text;
  final int level;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      headingLevel: level,
      child:
          Text(text, style: style ?? Theme.of(context).textTheme.headlineSmall),
    );
  }
}

class Portrait extends StatelessWidget {
  const Portrait({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.21),
      child: ColoredBox(
        color: Colors.white,
        child: Image.asset(
          AppConstants.photo,
          width: size,
          height: size,
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.7),
          semanticLabel: 'Portrait of ${AppConstants.name}',
        ),
      ),
    );
  }
}

/// [label] in a fixed column beside [child]; stacked on phones.
class LabelRow extends StatelessWidget {
  const LabelRow({
    super.key,
    required this.labelWidth,
    required this.label,
    required this.child,
    this.stackedGap = 4,
  });

  final double labelWidth;
  final Widget label;
  final Widget child;
  final double stackedGap;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < 600) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [label, SizedBox(height: stackedGap), child],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: labelWidth, child: label),
        const SizedBox(width: 32),
        Expanded(child: child),
      ],
    );
  }
}

/// A project's screenshots on a quiet panel.
class ScreenshotPanel extends StatelessWidget {
  const ScreenshotPanel({
    super.key,
    required this.project,
    this.count,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
    this.gap = 20,
  });

  final Project project;

  /// Show only the first [count] screenshots.
  final int? count;
  final EdgeInsets padding;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shots = project.screenshots.take(count ?? 99).toList();
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (i, path) in shots.indexed) ...[
                if (i > 0) SizedBox(width: gap),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 250),
                    child: AspectRatio(
                      aspectRatio: project.screenshotRatio,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          path,
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.medium,
                          semanticLabel: project.sampleScreenshots
                              ? 'Sample screen for ${project.title}'
                              : '${project.title} screenshot ${i + 1}',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (project.sampleScreenshots) ...[
            const SizedBox(height: 16),
            Text('Sample screens, not the real app',
                textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
