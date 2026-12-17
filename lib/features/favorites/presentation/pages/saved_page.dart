import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../products/presentation/controllers/products_controller.dart';
import '../../../products/presentation/widgets/product_card.dart';
import '../controllers/favorites_controller.dart';

class SavedPage extends StatefulWidget {
  const SavedPage({super.key});

  @override
  State<SavedPage> createState() => _SavedPageState();
}

class _SavedPageState extends State<SavedPage> {
  late final ProductsController _products = sl<ProductsController>()..load();
  final FavoritesController _favorites = sl<FavoritesController>();

  @override
  void dispose() {
    _products.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: ListenableBuilder(
        listenable: Listenable.merge([_products, _favorites]),
        builder: (context, _) {
          if (_products.isLoading && _products.all.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final saved = _products.all
              .where((p) => _favorites.isSaved(p.id))
              .toList();
          if (saved.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Nothing saved yet',
              message: 'Tap the heart on any product to keep it here.',
              actionLabel: 'Explore products',
              onAction: () => context.go(RoutePaths.shop),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            itemCount: saved.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 14,
              childAspectRatio: 0.565,
            ),
            itemBuilder: (context, i) {
              final p = saved[i];
              return ProductCard(
                product: p,
                onTap: () => context.push(RoutePaths.product(p.id)),
                onAdd: () {
                  sl<CartController>().add(p);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('${p.name} added to cart'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                },
              );
            },
          );
        },
      ),
    );
  }
}
