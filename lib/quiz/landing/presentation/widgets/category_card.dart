import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/category.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(category.colorArgb),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppLayout.categoryPadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.network(
                category.imageUrl,
                width: AppLayout.categoryIconSize,
                height: AppLayout.categoryIconSize,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.image_not_supported_outlined,
                  size: AppLayout.categoryIconSize,
                  color: AppColors.categoryForeground,
                ),
              ),
              const SizedBox(height: AppLayout.smallGap),
              Flexible(
                child: Text(
                  category.name,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).categoryTitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
