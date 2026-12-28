class Certification {
  final String title;
  final String issuer;
  final String issued;

  /// Where the credential can be checked.
  final String? url;

  const Certification({
    required this.title,
    required this.issuer,
    required this.issued,
    this.url,
  });

  factory Certification.fromJson(Map<String, dynamic> json) {
    return Certification(
      title: json['title'],
      issuer: json['issuer'],
      issued: json['issued'],
      url: json['url'],
    );
  }
}
