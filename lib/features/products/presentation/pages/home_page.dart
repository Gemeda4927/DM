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
import '../widgets/category_circles.dart';
import '../widgets/flash_deals.dart';
import '../widgets/perks_strip.dart';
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

  void _open(Product p) => context.push(RoutePaths.product(p.id));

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

  void _showSortSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sort products',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              for (final s in ProductSort.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    s.label,
                    style: TextStyle(
                      fontWeight: _controller.sort == s
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: Icon(
                    _controller.sort == s
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: _controller.sort == s
                        ? AppColors.primary
                        : AppColors.muted,
                  ),
                  onTap: () {
                    _controller.setSort(s);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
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

            SliverToBoxAdapter box(Widget child) =>
                SliverToBoxAdapter(child: child);
            SliverToBoxAdapter gap(double h) => box(SizedBox(height: h));

            return CustomScrollView(
              slivers: [
                box(const _Header()),
                box(
                  _SearchRow(
                    onChanged: _controller.search,
                    onFilter: _showSortSheet,
                    sortActive: _controller.sort != ProductSort.popular,
                  ),
                ),
                if (!filtering) ...[
                  box(PromoBanner(onShop: _controller.selectCategory)),
                  gap(18),
                  box(const PerksStrip()),
                  gap(24),
                ],
                box(const SectionHeader('Shop by category')),
                gap(14),
                box(
                  CategoryCircles(
                    selected: _controller.category,
                    onSelected: _controller.selectCategory,
                  ),
                ),
                if (!filtering) ...[
                  gap(18),
                  box(FlashDeals(products: _controller.deals, onTap: _open)),
                  gap(24),
                  box(
                    const SectionHeader(
                      'Trending now',
                      trailing: 'This week in Addis',
                    ),
                  ),
                  gap(12),
                  box(
                    TrendingList(products: _controller.trending, onTap: _open),
                  ),
                ],
                gap(18),
                box(
                  _GridHeader(
                    title:
                        _controller.category?.label ??
                        (filtering ? 'Results' : 'All products'),
                    count: products.length,
                    sortLabel: _controller.sort.label,
                    onSort: _showSortSheet,
                  ),
                ),
                gap(14),
                if (products.isEmpty)
                  box(
                    const Padding(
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
                          onTap: () => _open(p),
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

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primary, Color(0xFFE3A21A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.all(2.5),
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.face_retouching_natural_rounded,
                color: AppColors.primary,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selam, ${_greeting.toLowerCase()}',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                const Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        'Bole, Addis Ababa',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.ink,
                    ),
                  ],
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

class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.onChanged,
    required this.onFilter,
    required this.sortActive,
  });

  final ValueChanged<String> onChanged;
  final VoidCallback onFilter;
  final bool sortActive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search wigs, braids, lipstick…',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            elevation: 4,
            shadowColor: AppColors.primary.withValues(alpha: 0.4),
            child: InkWell(
              onTap: onFilter,
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 52,
                height: 52,
                child: Badge(
                  isLabelVisible: sortActive,
                  smallSize: 8,
                  backgroundColor: AppColors.gold,
                  alignment: const AlignmentDirectional(0.55, -0.55),
                  child: const Icon(Icons.tune_rounded, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GridHeader extends StatelessWidget {
  const _GridHeader({
    required this.title,
    required this.count,
    required this.sortLabel,
    required this.onSort,
  });

  final String title;
  final int count;
  final String sortLabel;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  '$count items',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onSort,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.swap_vert_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    sortLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
