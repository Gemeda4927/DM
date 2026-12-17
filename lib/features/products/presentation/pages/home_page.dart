import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../cart/presentation/widgets/cart_icon_button.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';
import '../../domain/entities/product.dart';
import '../controllers/products_controller.dart';
import '../widgets/category_chips.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_banner.dart';
import '../widgets/trending_list.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ProductsController _controller = sl<ProductsController>()..load();
  final CartController _cart = sl<CartController>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addToCart(Product product) {
    _cart.add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} added to cart'),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'VIEW',
            textColor: AppColors.gold,
            onPressed: () => context.go(RoutePaths.cart),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            if (_controller.isLoading && _controller.products.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_controller.error != null) {
              return EmptyState(
                icon: Icons.wifi_off_rounded,
                title: 'Something went wrong',
                message: _controller.error!,
                actionLabel: 'Try again',
                onAction: _controller.load,
              );
            }
            final products = _controller.products;
            final filtering =
                _controller.category != null || _controller.query.isNotEmpty;

            return CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: _Header()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: TextField(
                      onChanged: _controller.search,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        hintText: 'Search wigs, braids, lipstick…',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ),
                ),
                if (!filtering) ...[
                  const SliverToBoxAdapter(child: PromoBanner()),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  const SliverToBoxAdapter(
                    child: SectionHeader(
                      'Trending now',
                      trailing: 'This week in Addis',
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  SliverToBoxAdapter(
                    child: TrendingList(
                      products: _controller.trending,
                      onTap: (p) => context.push(RoutePaths.product(p.id)),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                ],
                const SliverToBoxAdapter(child: SectionHeader('Categories')),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverToBoxAdapter(
                  child: CategoryChips(
                    selected: _controller.category,
                    onSelected: _controller.selectCategory,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                SliverToBoxAdapter(
                  child: SectionHeader(
                    _controller.category?.label ??
                        (filtering ? 'Results' : 'All products'),
                    trailing: '${products.length} items',
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),
                if (products.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 24),
                      child: EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No products found',
                        message: 'Try another word or category.',
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                    sliver: SliverGrid.builder(
                      itemCount: products.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.565,
                          ),
                      itemBuilder: (context, i) {
                        final p = products[i];
                        return ProductCard(
                          product: p,
                          onTap: () => context.push(RoutePaths.product(p.id)),
                          onAdd: () => _addToCart(p),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Addis Ababa, Ethiopia',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Selam, beautiful',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          const NotificationBell(),
          const SizedBox(width: 8),
          const CartIconButton(),
        ],
      ),
    );
  }
}
