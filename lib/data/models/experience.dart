class Experience {
  final String title;
  final String company;

  /// Used where space is tight. Falls back to [company].
  final String shortName;

  /// "November 2024 – Present". The career chart is drawn from this.
  final String duration;

  final String description;
  final List<String> achievements;

  const Experience({
    required this.title,
    required this.company,
    required this.shortName,
    required this.duration,
    required this.description,
    required this.achievements,
  });

  factory Experience.fromJson(Map<String, dynamic> json) {
    return Experience(
      title: json['title'],
      company: json['company'],
      shortName: json['shortName'] ?? json['company'],
      duration: json['duration'],
      description: json['description'],
      achievements: List<String>.from(json['achievements']),
    );
  }
}
