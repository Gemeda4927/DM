import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../controllers/favorites_controller.dart';

/// Heart toggle used on product cards and the detail page.
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.productId, this.size = 18});

  final int productId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final favorites = sl<FavoritesController>();
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final saved = favorites.isSaved(productId);
        return Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 1.5,
          shadowColor: Colors.black26,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              final nowSaved = favorites.toggle(productId);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      nowSaved ? 'Saved to your list' : 'Removed from saved',
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
            },
            child: Padding(
              padding: EdgeInsets.all(size * 0.42),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, a) =>
                    ScaleTransition(scale: a, child: child),
                child: Icon(
                  saved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(saved),
                  size: size,
                  color: saved ? AppColors.primary : AppColors.ink,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
