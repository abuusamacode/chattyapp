class FaqModel {
  String id;
  String question;
  String answer;
  bool isVisible;
  String category;
  int likes;
  int dislikes;
  String userReaction; // 'like' | 'dislike' | ''

  FaqModel({
    this.id = '',
    required this.question,
    required this.answer,
    this.isVisible = false,
    this.category = 'General',
    this.likes = 0,
    this.dislikes = 0,
    this.userReaction = '',
  });

  FaqModel.fromJson(Map<String, dynamic> json)
      : id = json['id'] ?? '',
        question = json['question'] ?? '',
        answer = json['answer'] ?? '',
        isVisible = json['isVisible'] ?? false,
        category = json['category'] ?? 'General',
        likes = json['likes'] ?? 0,
        dislikes = json['dislikes'] ?? 0,
        userReaction = json['userReaction'] ?? '';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'isVisible': isVisible,
      'category': category,
      'likes': likes,
      'dislikes': dislikes,
      'userReaction': userReaction,
    };
  }
}
