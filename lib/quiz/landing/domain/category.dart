import '../../../core/constants/quiz_fields.dart';

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.colorArgb,
    required this.imageUrl,
  });

  factory Category.fromJson(Map<String, Object?> json) {
    return Category(
      id: json[QuizFields.id] as String,
      name: json[QuizFields.name] as String,
      colorArgb: json[QuizFields.color] as int,
      imageUrl: json[QuizFields.image] as String,
    );
  }

  final String id;
  final String name;
  final int colorArgb;
  final String imageUrl;
}
