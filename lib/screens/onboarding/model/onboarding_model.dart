class OnboardingModel {
  final String title;
  final String description;
  final String imageUrl;
  final String? videoUrl;
  final bool? active;

  OnboardingModel({
    required this.title,
    required this.description,
    required this.imageUrl,
    this.videoUrl,
    this.active,
  });

  // to map
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'active': active,
    };
  }

  // from map
  factory OnboardingModel.fromMap(Map<String, dynamic> map) {
    return OnboardingModel(
      title: map['title'],
      description: map['description'],
      imageUrl: map['imageUrl'],
      videoUrl: map['videoUrl'],
      active: map['active'],
    );
  }
}
