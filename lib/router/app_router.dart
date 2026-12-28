import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../presentation/blog_post_page.dart';
import '../presentation/components/not_found.dart';
import '../presentation/home_page.dart';
import '../presentation/project_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    errorBuilder: (_, __) => const NotFoundPage('Page not found'),
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (_, state) => _fade(state, const HomePage()),
      ),
      GoRoute(
        path: '/projects/:projectId',
        pageBuilder: (_, state) => _fade(
            state, ProjectPage(projectId: state.pathParameters['projectId']!)),
      ),
      GoRoute(
        path: '/blogs/:blogId',
        pageBuilder: (_, state) =>
            _fade(state, BlogPostPage(blogId: state.pathParameters['blogId']!)),
      ),
      // Addresses of the earlier separate pages.
      for (final (path, section) in const [
        ('/resume', HomeSection.experience),
        ('/portfolio', HomeSection.projects),
        ('/blogs', HomeSection.blogs),
      ])
        GoRoute(
          path: path,
          pageBuilder: (_, state) => _fade(state, HomePage(section: section)),
        ),
    ],
  );

  static Page<void> _fade(GoRouterState state, Widget child) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        child: child,
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 150),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      );
}
