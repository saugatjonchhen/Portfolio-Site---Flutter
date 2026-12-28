class Project {
  final String id;
  final String title;
  final String description;
  final List<String> tags;
  final String? imageUrl;
  final String? demoUrl;
  final String? sourceUrl;
  final String? client;

  /// Shown large on the home page.
  final bool featured;
  final List<String> screenshots;

  /// Width divided by height of the screenshots.
  final double screenshotRatio;

  /// True while [screenshots] are drawn samples; the page then says so.
  final bool sampleScreenshots;

  // The project's story. A part that is null is left out of the page.
  final String? role;
  final String? problem;
  final String? work;
  final String? result;

  const Project({
    required this.id,
    required this.title,
    required this.description,
    required this.tags,
    this.imageUrl,
    this.demoUrl,
    this.sourceUrl,
    this.client,
    this.featured = false,
    this.screenshots = const [],
    this.screenshotRatio = 540 / 1170,
    this.sampleScreenshots = false,
    this.role,
    this.problem,
    this.work,
    this.result,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      tags: List<String>.from(json['tags']),
      imageUrl: json['imageUrl'],
      demoUrl: json['demoUrl'],
      sourceUrl: json['sourceUrl'],
      client: json['client'],
      featured: json['featured'] ?? false,
      screenshots: List<String>.from(json['screenshots'] ?? const []),
      screenshotRatio: json['screenshotRatio'] ?? 540 / 1170,
      sampleScreenshots: json['sampleScreenshots'] ?? false,
      role: json['role'],
      problem: json['problem'],
      work: json['work'],
      result: json['result'],
    );
  }
}
