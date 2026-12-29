import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/certification.dart';
import '../data/models/education.dart';
import '../data/models/experience.dart';
import '../data/models/project.dart';
import '../data/services/portfolio_data_service.dart';

/// ----------------------------
/// STATE
/// ----------------------------
class PortfolioState {
  final List<Education> education;
  final List<Certification> certifications;
  final List<Experience> experience;
  final List<Project> projects;
  final Map<String, List<String>> skills;

  const PortfolioState({
    required this.education,
    required this.certifications,
    required this.experience,
    required this.projects,
    required this.skills,
  });

  factory PortfolioState.empty() {
    return const PortfolioState(
      education: [],
      certifications: [],
      experience: [],
      projects: [],
      skills: {},
    );
  }
}

/// ----------------------------
/// NOTIFIER
/// ----------------------------
class PortfolioNotifier extends AsyncNotifier<PortfolioState> {
  @override
  Future<PortfolioState> build() async {
    return _loadPortfolio();
  }

  Future<PortfolioState> _loadPortfolio() async {
    // Together, not one by one: each file costs a round trip to the server.
    final (education, certifications, experience, projects, skills) = await (
      PortfolioDataService.loadEducation(),
      PortfolioDataService.loadCertifications(),
      PortfolioDataService.loadExperience(),
      PortfolioDataService.loadProjects(),
      PortfolioDataService.loadSkills(),
    ).wait;

    return PortfolioState(
      education: education,
      certifications: certifications,
      experience: experience,
      projects: projects,
      skills: skills,
    );
  }
}

/// ----------------------------
/// PROVIDER
/// ----------------------------
final portfolioProvider =
    AsyncNotifierProvider<PortfolioNotifier, PortfolioState>(
  PortfolioNotifier.new,
);
