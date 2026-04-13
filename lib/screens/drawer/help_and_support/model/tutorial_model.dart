class TutorialModel {
  String id;
  String title;
  String description;
  bool isVisible;
  String type;
  String url;
  int likes;
  int dislikes;
  String userReaction;

  TutorialModel({
    this.id = '',
    required this.title,
    required this.description,
    this.isVisible = false,
    this.type = 'General',
    this.url = '',
    this.likes = 0,
    this.dislikes = 0,
    this.userReaction = '',
  });

  TutorialModel.fromJson(Map<String, dynamic> json)
      : id = json['id'] ?? '',
        title = json['title'] ?? '',
        description = json['description'] ?? '',
        isVisible = json['isVisible'] ?? false,
        type = json['type'] ?? 'General',
        url = json['url'] ?? '',
        likes = json['likes'] ?? 0,
        dislikes = json['dislikes'] ?? 0,
        userReaction = json['userReaction'] ?? '';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isVisible': isVisible,
      'type': type,
      'url': url,
      'likes': likes,
      'dislikes': dislikes,
      'userReaction': userReaction,
    };
  }
}
