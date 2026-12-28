import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void openUrl(String url) => launchUrl(Uri.parse(url));

/// A link: pointer cursor, keyboard access, visible focus ring. [builder] gets
/// true while the pointer is over it.
class Tappable extends StatefulWidget {
  const Tappable({
    super.key,
    required this.onTap,
    required this.builder,
    this.label,
  });

  final VoidCallback onTap;
  final Widget Function(bool hovered) builder;

  /// Read by screen readers instead of the visible content.
  final String? label;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: widget.label == null ? null : widget.onTap,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent:
              CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap()),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: _focused
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary, width: 2)
                  : null,
            ),
            child: widget.builder(_hovered),
          ),
        ),
      ),
    );
  }
}

/// A text link that turns to the accent colour under the pointer.
class TextLink extends StatelessWidget {
  const TextLink(
    this.text, {
    super.key,
    required this.onTap,
    this.style,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
  });

  final String text;
  final VoidCallback onTap;
  final TextStyle? style;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = style ?? theme.textTheme.labelLarge!;
    return Tappable(
      onTap: onTap,
      builder: (hovered) => Padding(
        padding: padding,
        child: Text(text,
            style: hovered
                ? base.copyWith(color: theme.colorScheme.primary)
                : base),
      ),
    );
  }
}

/// The one accent-coloured button on a page.
class AccentButton extends StatelessWidget {
  const AccentButton(this.text, {super.key, required this.onPressed});

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      child: Text(text),
    );
  }
}
