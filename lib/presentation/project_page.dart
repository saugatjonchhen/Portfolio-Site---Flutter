import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_constants.dart';
import '../data/models/project.dart';
import '../providers/portfolio_provider.dart';
import 'components/not_found.dart';
import 'components/page_parts.dart';
import 'components/tappable.dart';

class ProjectPage extends ConsumerWidget {
  const ProjectPage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(portfolioProvider).when(
          loading: () => const Scaffold(),
          error: (_, __) => const Scaffold(
              body: Center(
                  child: Text('The page could not be loaded. Please reload.'))),
          data: (data) {
            final projects = data.projects;
            final index = projects.indexWhere((p) => p.id == projectId);
            if (index < 0) return const NotFoundPage('Project not found');
            return _ProjectView(
              // A fresh scroll position for each project.
              key: ValueKey(projectId),
              project: projects[index],
              next: projects[(index + 1) % projects.length],
            );
          },
        );
  }
}

class _ProjectView extends StatelessWidget {
  const _ProjectView({super.key, required this.project, required this.next});

  final Project project;
  final Project next;

  static const _platforms = {'Android', 'iOS'};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final phone = width < 600;
    final hairline = BorderSide(color: theme.colorScheme.outlineVariant);

    final platforms = project.tags.where(_platforms.contains).join(', ');
    final topics =
        project.tags.where((t) => !_platforms.contains(t)).join(', ');
    final facts = {
      if (project.client != null) 'Company': project.client!,
      if (platforms.isNotEmpty) 'Platforms': platforms,
      if (topics.isNotEmpty) 'Technology and topics': topics,
      if (project.role != null) 'My role': project.role!,
    };
    final story = {
      if (project.problem != null) 'The problem': project.problem!,
      if (project.work != null) 'What the app does': project.work!,
      if (project.result != null) 'The result': project.result!,
    };

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (project.screenshots.isEmpty && project.imageUrl != null)
          Image.network(
            project.imageUrl!,
            width: 88,
            height: 88,
            fit: BoxFit.contain,
            semanticLabel: '${project.title} icon',
            frameBuilder: (_, child, frame, __) => frame == null
                ? const SizedBox(height: 112)
                : Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: ColoredBox(color: Colors.white, child: child))),
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        Heading(project.title,
            level: 1,
            style: text.displayLarge!.scaledTo((width * 0.08).clamp(48, 104))),
        const SizedBox(height: 18),
        Text(project.description,
            style: text.headlineSmall!.copyWith(
                fontWeight: FontWeight.w400,
                fontSize: phone ? 20 : 24,
                height: 1.4)),
      ],
    );
    final buttons = Wrap(
      spacing: 20,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (project.demoUrl != null)
          AccentButton(
              project.demoUrl!.contains('play.google.com')
                  ? 'View on Google Play'
                  : 'Visit website',
              onPressed: () => openUrl(project.demoUrl!)),
        if (project.sourceUrl != null)
          TextLink('View source', onTap: () => openUrl(project.sourceUrl!)),
      ],
    );

    return Scaffold(
      body: SelectionArea(
        child: SingleChildScrollView(
          primary: true,
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1168),
              padding: EdgeInsets.fromLTRB(
                  pageMargin(width), 24, pageMargin(width), 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextLink('Back to ${AppConstants.name}',
                      onTap: () => context.go('/')),
                  SizedBox(height: phone ? 32 : 56),
                  if (phone) ...[
                    heading,
                    const SizedBox(height: 24),
                    buttons,
                  ] else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: heading),
                        const SizedBox(width: 48),
                        buttons,
                      ],
                    ),
                  const SizedBox(height: 48),
                  if (project.screenshots.isNotEmpty) ...[
                    ScreenshotPanel(
                      project: project,
                      gap: (width * 0.03).clamp(12, 40),
                      padding: EdgeInsets.symmetric(
                          horizontal: phone ? 16 : 48,
                          vertical: phone ? 24 : 64),
                    ),
                    const SizedBox(height: 40),
                  ],
                  Wrap(
                    spacing: 48,
                    runSpacing: 24,
                    children: [
                      for (final fact in facts.entries)
                        ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 200),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(fact.key, style: text.bodySmall),
                              Text(fact.value, style: text.bodyMedium),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 56),
                  for (final part in story.entries)
                    Container(
                      decoration: BoxDecoration(border: Border(top: hairline)),
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: LabelRow(
                        labelWidth: 216,
                        stackedGap: 8,
                        label: Heading(part.key,
                            level: 2,
                            style: text.headlineSmall!.copyWith(fontSize: 22)),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: Text(part.value, style: text.bodyLarge),
                        ),
                      ),
                    ),
                  Tappable(
                    onTap: () => context.go('/projects/${next.id}'),
                    builder: (hovered) => Container(
                      width: double.infinity,
                      decoration: BoxDecoration(border: Border(top: hairline)),
                      padding: const EdgeInsets.only(top: 32),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 24,
                        children: [
                          Text('Next project',
                              style: text.bodyMedium!.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                          Text(next.title,
                              style: text.headlineLarge!.copyWith(
                                  color: hovered
                                      ? theme.colorScheme.primary
                                      : null)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
