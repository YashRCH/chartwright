class SlideModel {
  final String headline;
  final String narrative;

  SlideModel({
    required this.headline,
    required this.narrative,
  });

  factory SlideModel.fromJson(Map<String, dynamic> json) {
    return SlideModel(
      headline: json['headline']?.toString() ?? '',
      narrative: json['narrative']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'headline': headline,
    'narrative': narrative,
  };
}
