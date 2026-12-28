import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Cover image for a blog post, with an icon when the post has no image or
/// the image fails to load.
class BlogCover extends StatelessWidget {
  final String imageUrl;
  final double height;

  const BlogCover({super.key, required this.imageUrl, required this.height});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final placeholder = Center(
      child: FaIcon(
        FontAwesomeIcons.newspaper,
        size: 48,
        color: primary.withValues(alpha: 0.4),
      ),
    );

    return Container(
      height: height,
      width: double.infinity,
      color: primary.withValues(alpha: 0.1),
      child: imageUrl.isEmpty
          ? placeholder
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
            ),
    );
  }
}
