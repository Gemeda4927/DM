import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../domain/entities/product_category.dart';

/// Round photo tiles for each category, with a plum ring on the selected one.
class CategoryCircles extends StatelessWidget {
  const CategoryCircles({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ProductCategory? selected;
  final ValueChanged<ProductCategory?> onSelected;

  static const _img = 'https://images.unsplash.com/photo-';
  static const _q = '?w=300&q=70&auto=format&fit=crop';

  static const Map<ProductCategory, String> _photos = {
    ProductCategory.hair: '${_img}1634315775834-3e1ac73de6b6$_q',
    ProductCategory.braids: '${_img}1757866332661-d82bb649dbb8$_q',
    ProductCategory.hairCare: '${_img}1515377905703-c4788e51af15$_q',
    ProductCategory.makeup: '${_img}1596462502278-27bfdc403348$_q',
    ProductCategory.skinCare: '${_img}1573812461383-e5f8b759d12e$_q',
    ProductCategory.nailsFragrance: '${_img}1619607146034-5a05296c8f9a$_q',
  };

  @override
  Widget build(BuildContext context) {
    final options = <ProductCategory?>[null, ...ProductCategory.values];

    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final c = options[i];
          final isSelected = c == selected;
          return GestureDetector(
            onTap: () => onSelected(isSelected ? null : c),
            child: SizedBox(
              width: 70,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 68,
                    height: 68,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [AppColors.primary, Color(0xFFE3A21A)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected ? null : AppColors.border,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: c == null
                            ? const _AllTile()
                            : AppNetworkImage(_photos[c]!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    c?.label ?? 'All',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: isSelected ? AppColors.primary : AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AllTile extends StatelessWidget {
  const _AllTile();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFBEFF4), Color(0xFFF6E3EC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.grid_view_rounded,
          color: AppColors.primary,
          size: 26,
        ),
      ),
    );
  }
}
