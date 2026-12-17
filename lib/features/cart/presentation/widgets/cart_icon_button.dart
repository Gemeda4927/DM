import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../controllers/cart_controller.dart';

class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key, this.background = AppColors.surfaceAlt});

  final Color background;

  @override
  Widget build(BuildContext context) {
    final cart = sl<CartController>();
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) => IconButton(
        style: IconButton.styleFrom(backgroundColor: background),
        onPressed: () => context.go(RoutePaths.cart),
        icon: Badge(
          isLabelVisible: cart.count > 0,
          backgroundColor: AppColors.primary,
          label: Text('${cart.count}'),
          child: const Icon(Icons.shopping_bag_outlined, color: AppColors.ink),
        ),
      ),
    );
  }
}
