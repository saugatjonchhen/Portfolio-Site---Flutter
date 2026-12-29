class AppConstants {
  static const String name = 'Saugat Jonchhen';
  static const String role = 'Senior Mobile Developer';
  static const String photo = 'assets/images/img_profile.jpg';

  /// Files in web/cv, by the name shown in the download menu.
  static const Map<String, String> resumes = {
    'Global version': '/cv/Saugat-Jonchhen-CV-Global.pdf',
    'Nepal version': '/cv/Saugat-Jonchhen-CV-Nepal.pdf',
  };
  static const String emailUrl = 'mailto:saugat.john09@gmail.com';
  static const String githubUrl = 'https://github.com/saugatjonchhen';
  static const String linkedinUrl =
      'https://www.linkedin.com/in/saugat-john09/';

  static const Map<String, String> socials = {
    'GitHub': githubUrl,
    'LinkedIn': linkedinUrl,
    'X': 'https://www.x.com/SJonchhen',
    'Instagram': 'https://www.instagram.com/saugat.john09',
    'Facebook': 'https://www.facebook.com/saugat.john09',
  };

  /// From this width up, the profile panel stays fixed beside the content.
  static const double wideLayout = 1100;
}
