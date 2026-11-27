enum OnboardingIllustrationType { scanLabel, captureOptions, personalInsights }

class OnboardingPageEntity {
  const OnboardingPageEntity({
    required this.title,
    required this.description,
    required this.illustration,
  });

  final String title;
  final String description;
  final OnboardingIllustrationType illustration;
}