import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/month_range.dart';
import '../data/content/blog_content.dart';
import '../data/models/experience.dart';
import '../data/models/project.dart';
import '../main.dart'; // For themeModeProvider
import '../providers/portfolio_provider.dart';
import 'components/career_chart.dart';
import 'components/page_parts.dart';
import 'components/side_layout.dart';
import 'components/tappable.dart';

enum HomeSection {
  projects('Projects'),
  experience('Experience'),
  skills('Skills'),
  blogs('Blogs'),
  contact('Contact');

  const HomeSection(this.label);
  final String label;
}

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.section});

  /// Where the page opens. /resume, /portfolio and /blogs use this.
  final HomeSection? section;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _sections = {for (final s in HomeSection.values) s: GlobalKey()};
  List<GlobalKey> _jobs = [];

  /// Remembers the scroll position while a project or blog post is open.
  static final _memory = PageStorageBucket();

  /// Where the page was last placed for [HomePage.section].
  double? _heldAt = 0;

  /// False until the first jump, so the top of the page never flashes by.
  late bool _placed = widget.section == null;

  /// Keeps the requested section in view while fonts load and change the
  /// page's height, until the visitor scrolls.
  bool _holdSection(ScrollMetricsNotification notification) {
    if (_heldAt == null || notification.depth != 0) return false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _placeAtSection());
    // This runs after the frame is done, so ask for the one that calls it.
    WidgetsBinding.instance.scheduleFrame();
    return false;
  }

  void _placeAtSection() {
    if (!mounted || _heldAt == null) return;
    final position = PrimaryScrollController.of(context).position;
    final moved = position.pixels != _heldAt &&
        position.pixels != position.maxScrollExtent;
    if (moved) {
      _heldAt = null;
      return;
    }
    scrollToKey(_sections[widget.section]!, animate: false);
    _heldAt = position.pixels;
    if (!_placed) setState(() => _placed = true);
  }

  @override
  Widget build(BuildContext context) {
    return ref.watch(portfolioProvider).when(
          loading: () => const Scaffold(),
          error: (_, __) => const Scaffold(
              body: Center(
                  child: Text('The page could not be loaded. Please reload.'))),
          data: (data) {
            if (_jobs.length != data.experience.length) {
              _jobs = [for (final _ in data.experience) GlobalKey()];
            }
            final page = SideLayout(
              panelWidth: 370,
              panel: _Panel(
                  sections: _sections, jobs: data.experience, jobKeys: _jobs),
              content: _content(data),
            );
            if (widget.section != null) {
              if (!_placed) {
                WidgetsBinding.instance
                    .addPostFrameCallback((_) => _placeAtSection());
              }
              return NotificationListener<ScrollMetricsNotification>(
                  onNotification: _holdSection,
                  child: Opacity(opacity: _placed ? 1 : 0, child: page));
            }
            return PageStorage(bucket: _memory, child: page);
          },
        );
  }

  Widget _content(PortfolioState data) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= AppConstants.wideLayout;
    final hairline = BorderSide(color: theme.colorScheme.outlineVariant);
    final quiet =
        text.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final blogs = [...BlogsContent.blogs]
      ..sort((a, b) => b.publishDate.compareTo(a.publishDate));

    Widget title(String label, [HomeSection? section]) => Padding(
          key: _sections[section],
          padding: const EdgeInsets.only(bottom: 28),
          child: Heading(label, level: 2),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: wide ? 64 : 32),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text(
            'Passionate about creating intuitive and engaging user '
            'experiences. Specialized in transforming ideas into beautifully '
            'crafted, performant applications. Shared first prize in a code '
            'competition at a Flutter Kathmandu meetup.',
            style: text.headlineMedium!
                .copyWith(fontSize: (width * 0.023).clamp(22, 28)),
          ),
        ),
        const SizedBox(height: 72),
        title('Projects', HomeSection.projects),
        for (final project in data.projects.where((p) => p.featured))
          _FeaturedProject(project: project),
        for (final project in data.projects.where((p) => !p.featured))
          _ProjectRow(project: project),
        Divider(height: 1, color: hairline.color),
        const SizedBox(height: 88),
        title('Experience', HomeSection.experience),
        ReadingTracker(
          targets: _jobs,
          builder: (_, current) => Column(children: [
            for (final (i, job) in data.experience.indexed)
              Padding(
                key: _jobs[i],
                padding: const EdgeInsets.only(bottom: 40),
                child: _Job(job: job, current: i == current),
              ),
          ]),
        ),
        const SizedBox(height: 48),
        title('Skills', HomeSection.skills),
        for (final group in data.skills.entries)
          Container(
            decoration: BoxDecoration(border: Border(top: hairline)),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: LabelRow(
              labelWidth: 210,
              stackedGap: 0,
              label: Text(group.key,
                  style:
                      text.bodyMedium!.copyWith(fontWeight: FontWeight.w500)),
              child: Text(group.value.join(', '), style: quiet),
            ),
          ),
        const SizedBox(height: 88),
        title('Education'),
        for (final item in data.education)
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: LabelRow(
              labelWidth: 150,
              stackedGap: 0,
              label: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(item.years.replaceAll(' - ', ' – '),
                    style: text.bodySmall),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.degree,
                      style: text.bodyMedium!
                          .copyWith(fontWeight: FontWeight.w500)),
                  Text(item.institution, style: quiet),
                ],
              ),
            ),
          ),
        const SizedBox(height: 64),
        if (data.certifications.isNotEmpty) ...[
          title('Certifications'),
          for (final item in data.certifications)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: LabelRow(
                labelWidth: 150,
                stackedGap: 0,
                label: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(item.issued, style: text.bodySmall),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        style: text.bodyMedium!
                            .copyWith(fontWeight: FontWeight.w500)),
                    Text(item.issuer, style: quiet),
                    if (item.url != null)
                      TextLink('Show credential',
                          style: text.labelMedium!
                              .copyWith(color: theme.colorScheme.primary),
                          onTap: () => openUrl(item.url!)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 64),
        ],
        title('Blogs', HomeSection.blogs),
        for (final blog in blogs)
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Tappable(
              onTap: () => context.go('/blogs/${blog.id}'),
              builder: (hovered) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(blog.title,
                      style: text.titleLarge!.copyWith(
                          color: hovered ? theme.colorScheme.primary : null)),
                  const SizedBox(height: 6),
                  Text('${formatDate(blog.publishDate)}, ${blog.readTime}',
                      style: text.bodySmall),
                ],
              ),
            ),
          ),
        const SizedBox(height: 76),
        ConstrainedBox(
          key: _sections[HomeSection.contact],
          constraints: const BoxConstraints(maxWidth: 640),
          child: Heading(
            'Interested in working together or just want to say hi? '
            'My inbox is always open!',
            level: 2,
            style: text.displaySmall!
                .scaledTo((width * 0.036).clamp(30, 46))
                .copyWith(height: 1.12),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 24,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AccentButton('Email',
                onPressed: () => openUrl(AppConstants.emailUrl)),
            TextLink('LinkedIn',
                onTap: () => openUrl(AppConstants.linkedinUrl)),
            TextLink('GitHub', onTap: () => openUrl(AppConstants.githubUrl)),
          ],
        ),
        const SizedBox(height: 96),
      ],
    );
  }
}

class _Panel extends ConsumerWidget {
  const _Panel(
      {required this.sections, required this.jobs, required this.jobKeys});

  final Map<HomeSection, GlobalKey> sections;
  final List<Experience> jobs;
  final List<GlobalKey> jobKeys;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final quiet = text.labelLarge!.copyWith(
        color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w400);
    final dark = theme.brightness == Brightness.dark;
    final wide = MediaQuery.sizeOf(context).width >= AppConstants.wideLayout;

    return Padding(
      padding: EdgeInsets.only(top: wide ? 64 : 48, bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Portrait(size: 76),
          const SizedBox(height: 24),
          Heading(AppConstants.name, level: 1, style: text.displaySmall),
          const SizedBox(height: 10),
          Text(AppConstants.role, style: text.titleMedium),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Text(
              'Architecting elegant, high-performance cross-platform '
              'experiences with Flutter.',
              style: text.bodyMedium!
                  .copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(spacing: 14, children: [
            for (final MapEntry(key: section, value: key) in sections.entries)
              TextLink(section.label,
                  style: text.labelMedium, onTap: () => scrollToKey(key)),
          ]),
          const SizedBox(height: 20),
          if (jobs.isNotEmpty)
            ReadingTracker(
              targets: jobKeys,
              builder: (_, current) => CareerChart(
                jobs: jobs,
                current: current,
                now: DateTime.now(),
                onSelect: (i) => scrollToKey(jobKeys[i]),
              ),
            ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 20,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MenuAnchor(
                alignmentOffset: const Offset(0, 8),
                menuChildren: [
                  for (final MapEntry(key: name, value: url)
                      in AppConstants.resumes.entries)
                    MenuItemButton(
                      onPressed: () => openUrl(url),
                      child: Text(name),
                    ),
                ],
                builder: (_, menu, __) => FilledButton(
                  onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Download resume'),
                      SizedBox(width: 8),
                      Icon(Icons.expand_more, size: 20),
                    ],
                  ),
                ),
              ),
              TextLink(
                dark ? 'Light mode' : 'Dark mode',
                style: quiet,
                onTap: () => ref.read(themeModeProvider.notifier).state =
                    dark ? ThemeMode.light : ThemeMode.dark,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 16, children: [
            for (final MapEntry(key: name, value: url)
                in AppConstants.socials.entries)
              TextLink(name,
                  style: quiet.copyWith(fontSize: 15),
                  onTap: () => openUrl(url)),
          ]),
        ],
      ),
    );
  }
}

class _FeaturedProject extends StatelessWidget {
  const _FeaturedProject({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    void open() => context.go('/projects/${project.id}');

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Heading(project.title, level: 3, style: text.headlineLarge),
        const SizedBox(height: 12),
        Text(project.description, style: text.bodyMedium),
        const SizedBox(height: 12),
        if (project.client != null)
          Text(project.client!, style: text.bodySmall),
        Text(project.tags.join(', '), style: text.bodySmall),
        const SizedBox(height: 4),
        TextLink('See the project',
            style: text.labelLarge!.copyWith(color: theme.colorScheme.primary),
            onTap: open),
      ],
    );
    final screens = Tappable(
      label: 'See ${project.title}',
      onTap: open,
      builder: (_) => ScreenshotPanel(project: project, count: 2),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 56),
      child: MediaQuery.sizeOf(context).width < 600
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [screens, const SizedBox(height: 24), details])
          : Row(children: [
              Expanded(flex: 58, child: screens),
              const SizedBox(width: 40),
              Expanded(flex: 42, child: details),
            ]),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tappable(
      onTap: () => context.go('/projects/${project.id}'),
      builder: (hovered) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
            border: Border(
                top: BorderSide(color: theme.colorScheme.outlineVariant))),
        child: LabelRow(
          labelWidth: 230,
          stackedGap: 0,
          label: Text(project.title,
              style: theme.textTheme.titleSmall!
                  .copyWith(color: hovered ? theme.colorScheme.primary : null)),
          child: Text(project.description,
              style: theme.textTheme.bodyMedium!
                  .copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
      ),
    );
  }
}

class _Job extends StatelessWidget {
  const _Job({required this.job, required this.current});

  final Experience job;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final phone = MediaQuery.sizeOf(context).width < 600;
    return LabelRow(
      labelWidth: 150,
      label: Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Text(shortDates(job.duration).join(phone ? ' – ' : ' –\n'),
            style: text.bodySmall!
                .copyWith(color: current ? theme.colorScheme.primary : null)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Heading(job.company, level: 3, style: text.titleLarge),
          Text(job.title, style: text.bodyMedium),
          const SizedBox(height: 8),
          Text(
            [
              job.description,
              for (final item in job.achievements) '$item.',
            ].join(' '),
            style: text.bodyMedium!
                .copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
