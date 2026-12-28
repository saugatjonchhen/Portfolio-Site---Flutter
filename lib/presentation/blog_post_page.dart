import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/article_sections.dart';
import '../core/utils/month_range.dart';
import '../data/content/blog_content.dart';
import '../data/models/blog.dart';
import 'components/not_found.dart';
import 'components/page_parts.dart';
import 'components/side_layout.dart';
import 'components/tappable.dart';

class BlogPostPage extends StatelessWidget {
  const BlogPostPage({super.key, required this.blogId});

  final String blogId;

  @override
  Widget build(BuildContext context) {
    final blogs = [...BlogsContent.blogs]
      ..sort((a, b) => b.publishDate.compareTo(a.publishDate));
    final index = blogs.indexWhere((b) => b.id == blogId);
    if (index < 0) return const NotFoundPage('Blog post not found');
    return _BlogPostView(
      // A fresh scroll position and contents list for each post.
      key: ValueKey(blogId),
      blog: blogs[index],
      next: blogs[(index + 1) % blogs.length],
    );
  }
}

class _BlogPostView extends StatefulWidget {
  const _BlogPostView({super.key, required this.blog, required this.next});

  final Blog blog;
  final Blog next;

  @override
  State<_BlogPostView> createState() => _BlogPostViewState();
}

class _BlogPostViewState extends State<_BlogPostView> {
  late final _sections = splitArticle(widget.blog.content);
  late final _keys = [for (final _ in _sections) GlobalKey()];

  @override
  Widget build(BuildContext context) {
    return SideLayout(
        panelWidth: 300, panel: _panel(context), content: _article(context));
  }

  Widget _panel(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final wide = MediaQuery.sizeOf(context).width >= AppConstants.wideLayout;

    return Padding(
      padding: EdgeInsets.only(top: wide ? 48 : 24, bottom: wide ? 32 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tappable(
            onTap: () => context.go('/'),
            builder: (hovered) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Portrait(size: 52),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppConstants.name,
                        style: text.labelLarge!.copyWith(
                            color: hovered ? theme.colorScheme.primary : null)),
                    Text(AppConstants.role, style: text.bodySmall),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextLink('All blogs', onTap: () => context.go('/blogs')),
          // On phones the article comes first, so the list is left out.
          if (wide) ...[
            const SizedBox(height: 16),
            Text('In this post', style: text.bodySmall),
            const SizedBox(height: 4),
            ReadingTracker(
              targets: _keys,
              builder: (_, current) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, section) in _sections.indexed)
                    if (section.title.isNotEmpty)
                      TextLink(
                        section.title,
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        style: text.bodySmall!.copyWith(
                          height: 1.4,
                          color: i == current
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                        ),
                        onTap: () => scrollToKey(_keys[i]),
                      ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _article(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final blog = widget.blog;
    final next = widget.next;
    final style = _markdownStyle(theme);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: width >= AppConstants.wideLayout ? 48 : 32),
          Heading(blog.title,
              level: 1,
              style:
                  text.displayMedium!.scaledTo((width * 0.04).clamp(34, 54))),
          const SizedBox(height: 20),
          Text(
              '${formatDate(blog.publishDate)}, ${blog.readTime}, '
              '${blog.category}',
              style: text.bodySmall),
          const SizedBox(height: 48),
          for (final (i, section) in _sections.indexed)
            Padding(
              key: _keys[i],
              padding: const EdgeInsets.only(bottom: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (section.title.isNotEmpty) ...[
                    Heading(section.title,
                        level: 2,
                        style: text.headlineMedium!.copyWith(
                            fontWeight: FontWeight.w500, height: 1.25)),
                    const SizedBox(height: 16),
                  ],
                  MarkdownBody(
                    data: section.body,
                    styleSheet: style,
                    onTapLink: (_, href, __) {
                      if (href != null) openUrl(href);
                    },
                  ),
                ],
              ),
            ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          const SizedBox(height: 24),
          Text(blog.tags.join(', '), style: text.bodySmall),
          const SizedBox(height: 56),
          Tappable(
            onTap: () => context.go('/blogs/${next.id}'),
            builder: (hovered) => Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Next post', style: text.bodySmall),
                  const SizedBox(height: 8),
                  Text(next.title,
                      style: text.headlineSmall!.copyWith(
                          color: hovered ? theme.colorScheme.primary : null)),
                  const SizedBox(height: 10),
                  Text('${formatDate(next.publishDate)}, ${next.readTime}',
                      style: text.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 96),
        ],
      ),
    );
  }

  MarkdownStyleSheet _markdownStyle(ThemeData theme) {
    final text = theme.textTheme;
    final body = text.bodyLarge!;
    final panel = theme.colorScheme.surfaceContainer;
    final minor = text.titleLarge!;
    return MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: body,
      listBullet: body,
      strong: TextStyle(
          fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface),
      a: TextStyle(color: theme.colorScheme.primary),
      h3: minor.copyWith(fontSize: 22),
      h3Padding: const EdgeInsets.only(top: 16),
      h4: minor.copyWith(fontSize: 19),
      h4Padding: const EdgeInsets.only(top: 8),
      blockSpacing: 16,
      listIndent: 28,
      code: text.labelSmall!.copyWith(backgroundColor: panel),
      codeblockPadding: const EdgeInsets.all(20),
      codeblockDecoration:
          BoxDecoration(color: panel, borderRadius: BorderRadius.circular(10)),
    );
  }
}
