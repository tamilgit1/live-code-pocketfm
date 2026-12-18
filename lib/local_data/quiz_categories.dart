import '../core/constants/quiz_fields.dart';
import '../core/theme/category_colors.dart';

abstract final class CategoryIds {
  static const geography = 'geography';
  static const literature = 'literature';
  static const history = 'history';
  static const indianPolitics = 'indian-politics';
  static const science = 'science';
}

abstract final class QuizCategories {
  static const _iconBaseUrl =
      'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/72x72';

  static const data = <Map<String, Object>>[
    {
      QuizFields.id: CategoryIds.geography,
      QuizFields.name: 'Geography',
      QuizFields.color: CategoryColors.geography,
      QuizFields.image: '$_iconBaseUrl/1f30d.png',
    },
    {
      QuizFields.id: CategoryIds.literature,
      QuizFields.name: 'Literature',
      QuizFields.color: CategoryColors.literature,
      QuizFields.image: '$_iconBaseUrl/1f4da.png',
    },
    {
      QuizFields.id: CategoryIds.history,
      QuizFields.name: 'History',
      QuizFields.color: CategoryColors.history,
      QuizFields.image: '$_iconBaseUrl/1f4dc.png',
    },
    {
      QuizFields.id: CategoryIds.indianPolitics,
      QuizFields.name: 'Indian Politics',
      QuizFields.color: CategoryColors.indianPolitics,
      QuizFields.image: '$_iconBaseUrl/1f3db.png',
    },
    {
      QuizFields.id: CategoryIds.science,
      QuizFields.name: 'Science',
      QuizFields.color: CategoryColors.science,
      QuizFields.image: '$_iconBaseUrl/1f52c.png',
    },
  ];
}
