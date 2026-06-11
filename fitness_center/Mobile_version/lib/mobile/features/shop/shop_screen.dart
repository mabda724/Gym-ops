// ═══════════════════════════════════════════════════════════════
// Shop Screen — Browse Products + Cart + Orders
// Upgraded with animations, pull-to-refresh, and tap feedback
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/mobile_theme.dart';
import '../../core/i18n/app_localizations.dart';
import '../../core/widgets/mobile_ui_utils.dart';
import '../../core/widgets/dynamic_search_widget.dart';
import '../../core/widgets/consistent_card_widget.dart';
import '../../core/widgets/visual_timeline_widget.dart';
import '../../providers/mobile_providers.dart';
import '../../models/mobile_models.dart';

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});
  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  String _selectedCategory = 'all';
  final List<ShopCartItem> _cart = [];
  String _searchQuery = '';
  String _sortBy =
      'popularity'; // popularity, priceLowHigh, priceHighLow, newest
  final Set<String> _wishlist = {};

  // Pillar 2: Dynamic Intent Search Architecture
  final List<String> _recentSearches = [
    'Protein Powder',
    'Workout Gloves',
    'Shaker Bottle',
  ];

  final List<String> _trendingItems = [
    'Whey Protein',
    'Pre-Workout',
    'BCAA',
    'Creatine',
  ];

  final List<String> _personalizedRecommendations = [
    'Vitamin D',
    'Omega-3',
    'Multivitamins',
  ];

  void _handleSearch(String query) {
    setState(() => _searchQuery = query);
    // Add to recent searches if not already present
    if (query.isNotEmpty && !_recentSearches.contains(query)) {
      setState(() {
        _recentSearches.insert(0, query);
        if (_recentSearches.length > 5) {
          _recentSearches.removeLast();
        }
      });
    }
  }

  void _toggleWishlist(String productId) {
    setState(() {
      if (_wishlist.contains(productId)) {
        _wishlist.remove(productId);
      } else {
        _wishlist.add(productId);
      }
    });
  }

  List<MobileProduct> _sortProducts(List<MobileProduct> products) {
    switch (_sortBy) {
      case 'priceLowHigh':
        return products..sort((a, b) => a.price.compareTo(b.price));
      case 'priceHighLow':
        return products..sort((a, b) => b.price.compareTo(a.price));
      case 'newest':
        return products..sort((a, b) => b.id.compareTo(a.id));
      default: // popularity
        return products..sort((a, b) => b.id.hashCode.compareTo(a.id.hashCode));
    }
  }

  IconData _getSortIcon() {
    switch (_sortBy) {
      case 'priceLowHigh':
        return Icons.arrow_upward_rounded;
      case 'priceHighLow':
        return Icons.arrow_downward_rounded;
      case 'newest':
        return Icons.new_releases_rounded;
      default:
        return Icons.trending_up_rounded;
    }
  }

  void _showSearchSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (ctx, controller) => Container(
          decoration: const BoxDecoration(
            color: MobileColors.darkSurface2,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: MobileColors.darkBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: DynamicSearchWidget(
                  onSearch: (query) {
                    _handleSearch(query);
                    Navigator.pop(ctx);
                  },
                  recentSearches: _recentSearches,
                  trendingItems: _trendingItems,
                  personalizedRecommendations: _personalizedRecommendations,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSortBottomSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: MobileColors.darkSurface2,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: MobileColors.darkBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.sortProducts,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Icon(
                        Icons.close_rounded,
                        color: MobileColors.darkText2,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Sort Options
              _buildSortOption(
                ctx,
                l10n.popularity,
                'popularity',
                Icons.trending_up_rounded,
              ),
              _buildSortOption(
                ctx,
                l10n.priceLowHigh,
                'priceLowHigh',
                Icons.arrow_upward_rounded,
              ),
              _buildSortOption(
                ctx,
                l10n.priceHighLow,
                'priceHighLow',
                Icons.arrow_downward_rounded,
              ),
              _buildSortOption(
                ctx,
                l10n.newest,
                'newest',
                Icons.new_releases_rounded,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final isSelected = _sortBy == value;
    return GestureDetector(
      onTap: () {
        setState(() => _sortBy = value);
        Navigator.pop(context);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? MobileColors.primary.withValues(alpha: 0.1)
              : MobileColors.darkBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? MobileColors.primary : MobileColors.darkBorder,
            width: isSelected ? 1.5 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? MobileColors.primary : MobileColors.darkText3,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                color: isSelected
                    ? MobileColors.primary
                    : MobileColors.darkText,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(Icons.check_rounded, color: MobileColors.primary, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(mobileAuthProvider);
    final productsAsync = ref.watch(productsProvider);

    // Pillar 1: User-State Adaptive Logic
    final userState = user?.userState ?? UserState.new_user;

    return Scaffold(
      backgroundColor: MobileColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.shop,
                    style: GoogleFonts.inter(
                      color: MobileColors.darkText,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // Cart badge
                  GestureDetector(
                    onTap: () {
                      HapticHelper.light();
                      _showCart(context);
                    },
                    child: Stack(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: MobileColors.darkSurface2,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.shopping_cart_outlined,
                            color: MobileColors.darkText,
                            size: 22,
                          ),
                        ),
                        if (_cart.isNotEmpty)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: MobileColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${_cart.length}',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF051424),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Unified Filter Bar — Search + Sort + Categories
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search + Sort row
                  Row(
                    children: [
                      // Search field
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _showSearchSheet(context),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: MobileColors.darkSurface2,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: MobileColors.darkBorder,
                                width: 0.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.search_rounded,
                                  color: MobileColors.darkText3,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _searchQuery.isEmpty
                                        ? l10n.search
                                        : _searchQuery,
                                    style: GoogleFonts.outfit(
                                      color: _searchQuery.isEmpty
                                          ? MobileColors.darkText3
                                          : MobileColors.darkText,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (_searchQuery.isNotEmpty)
                                  GestureDetector(
                                    onTap: () => setState(() => _searchQuery = ''),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      child: Icon(
                                        Icons.close_rounded,
                                        color: MobileColors.darkText3,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Sort button
                      GestureDetector(
                        onTap: () => _showSortBottomSheet(context),
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: MobileColors.darkSurface2,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: MobileColors.darkBorder,
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.sort_rounded,
                                color: MobileColors.darkText2,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                l10n.sortBy,
                                style: GoogleFonts.outfit(
                                  color: MobileColors.darkText2,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Category pills — horizontal scrollable
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _CategoryPill(
                          label: l10n.filter,
                          icon: Icons.tune_rounded,
                          isActive: _selectedCategory == 'all',
                          onTap: () {
                            HapticHelper.medium();
                            setState(() => _selectedCategory = 'all');
                          },
                        ),
                        const SizedBox(width: 8),
                        _CategoryPill(
                          label: l10n.supplements,
                          icon: Icons.science_rounded,
                          isActive: _selectedCategory == 'supplements',
                          onTap: () {
                            HapticHelper.medium();
                            setState(() => _selectedCategory = 'supplements');
                          },
                        ),
                        const SizedBox(width: 8),
                        _CategoryPill(
                          label: l10n.apparel,
                          icon: Icons.checkroom_rounded,
                          isActive: _selectedCategory == 'apparel',
                          onTap: () {
                            HapticHelper.medium();
                            setState(() => _selectedCategory = 'apparel');
                          },
                        ),
                        const SizedBox(width: 8),
                        _CategoryPill(
                          label: l10n.accessories,
                          icon: Icons.backpack_rounded,
                          isActive: _selectedCategory == 'accessories',
                          onTap: () {
                            HapticHelper.medium();
                            setState(() => _selectedCategory = 'accessories');
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Products grid
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  HapticHelper.light();
                  ref.invalidate(productsProvider);
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                color: MobileColors.primary,
                backgroundColor: MobileColors.darkSurface,
                child: productsAsync.when(
                  loading: () => GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.75,
                        ),
                    itemCount: 6,
                    itemBuilder: (context, i) => SkeletonCard(height: 220),
                  ),
                  error: (e, _) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: MobileColors.danger,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.error,
                          style: GoogleFonts.inter(
                            color: MobileColors.danger,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => ref.invalidate(productsProvider),
                          child: Text(
                            l10n.retry,
                            style: GoogleFonts.inter(
                              color: MobileColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  data: (products) {
                    // Pillar 2: Filter by both category and search query
                    var filtered = _selectedCategory == 'all'
                        ? products
                        : products
                              .where((p) => p.category == _selectedCategory)
                              .toList();

                    // Apply search query filter
                    if (_searchQuery.isNotEmpty) {
                      filtered = filtered
                          .where(
                            (p) =>
                                p.name.toLowerCase().contains(
                                  _searchQuery.toLowerCase(),
                                ) ||
                                p.description?.toLowerCase().contains(
                                      _searchQuery.toLowerCase(),
                                    ) ==
                                    true,
                          )
                          .toList();
                    }

                    if (filtered.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              color: MobileColors.darkText3,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.noProductsFound,
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText3,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.tryDifferentSearch,
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText3,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.68,
                          ),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final sortedProducts = _sortProducts(filtered);
                        return StaggeredAnimation(
                          index: i,
                          totalItems: sortedProducts.length,
                          delay: const Duration(milliseconds: 60),
                          child: _ProductCard(
                            product: sortedProducts[i],
                            l10n: l10n,
                            isWishlisted: _wishlist.contains(
                              sortedProducts[i].id,
                            ),
                            onAddToCart: () {
                              HapticHelper.medium();
                              setState(() {
                                _cart.add(
                                  ShopCartItem(
                                    product: sortedProducts[i],
                                    quantity: 1,
                                  ),
                                );
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${l10n.addToCart}: ${sortedProducts[i].name}',
                                  ),
                                  backgroundColor: MobileColors.success,
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            onToggleWishlist: () {
                              HapticHelper.light();
                              _toggleWishlist(sortedProducts[i].id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _wishlist.contains(sortedProducts[i].id)
                                        ? '${l10n.addToWishlist}: ${sortedProducts[i].name}'
                                        : '${l10n.removeFromWishlist}: ${sortedProducts[i].name}',
                                  ),
                                  backgroundColor: MobileColors.info,
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCart(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (ctx, controller) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF051424),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: MobileColors.darkBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.cart,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${_cart.length} ${l10n.items}',
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText3,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _cart.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: MobileColors.darkSurface2,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.shopping_cart_outlined,
                                color: MobileColors.darkText3,
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              l10n.emptyCart,
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText3,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.startAddingItems,
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText3,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Start adding items to your cart',
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText3.withValues(
                                  alpha: 0.6,
                                ),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: controller,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: _cart.length,
                        itemBuilder: (ctx, i) {
                          final item = _cart[i];
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  MobileColors.darkSurface2,
                                  MobileColors.darkSurface2.withValues(
                                    alpha: 0.8,
                                  ),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: MobileColors.darkBorder.withValues(
                                  alpha: 0.3,
                                ),
                                width: 0.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Product info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.name,
                                        style: GoogleFonts.inter(
                                          color: MobileColors.darkText,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${item.product.price.toStringAsFixed(0)}',
                                        style: GoogleFonts.inter(
                                          color: MobileColors.primary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Quantity controls
                                Container(
                                  decoration: BoxDecoration(
                                    color: MobileColors.darkBg,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: MobileColors.darkBorder,
                                      width: 0.5,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          Icons.remove_rounded,
                                          color: item.quantity > 1
                                              ? MobileColors.darkText
                                              : MobileColors.danger,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          HapticHelper.light();
                                          setState(() {
                                            if (item.quantity > 1) {
                                              _cart[i] = ShopCartItem(
                                                product: item.product,
                                                quantity: item.quantity - 1,
                                              );
                                            } else {
                                              _cart.removeAt(i);
                                            }
                                          });
                                        },
                                        padding: const EdgeInsets.all(8),
                                        constraints: const BoxConstraints(
                                          minWidth: 44,
                                          minHeight: 44,
                                        ),
                                      ),
                                      Container(
                                        width: 32,
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${item.quantity}',
                                          style: GoogleFonts.inter(
                                            color: MobileColors.darkText,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.add_rounded,
                                          color: MobileColors.primary,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          HapticHelper.light();
                                          setState(() {
                                            _cart[i] = ShopCartItem(
                                              product: item.product,
                                              quantity: item.quantity + 1,
                                            );
                                          });
                                        },
                                        padding: const EdgeInsets.all(8),
                                        constraints: const BoxConstraints(
                                          minWidth: 44,
                                          minHeight: 44,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              // Total + Checkout
              if (_cart.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: MobileColors.darkSurface2,
                    border: Border(
                      top: BorderSide(color: MobileColors.darkBorder),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.total,
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText3,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '\$${_cart.fold(0.0, (sum, item) => sum + item.product.price * item.quantity).toStringAsFixed(0)}',
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GlowButton(
                        label: l10n.checkout,
                        onPressed: () async {
                          await _placeOrder();
                          if (mounted) Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _placeOrder() async {
    final user = ref.read(mobileAuthProvider);
    if (user == null) return;
    final svc = ref.read(mobileServiceProvider);

    final totalPrice = _cart.fold(
      0.0,
      (sum, item) => sum + item.product.price * item.quantity,
    );

    final orderItems = _cart
        .map(
          (item) => ({
            'product_id': item.product.id,
            'quantity': item.quantity,
            'unit_price': item.product.price,
          }),
        )
        .toList();

    await svc.createOrder(
      memberId: user.id,
      totalPrice: totalPrice,
      items: orderItems,
    );

    setState(() => _cart.clear());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).orderPlaced),
          backgroundColor: MobileColors.success,
        ),
      );

      // Pillar 3: Show order tracking after purchase
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _showOrderTracking(context);
        }
      });
    }
  }

  // Pillar 3: Post-Purchase & Post-Action Reassurance
  // Show order tracking with visual timeline
  void _showOrderTracking(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (ctx, controller) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF051424),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: MobileColors.darkBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.orderTracking,
                      style: GoogleFonts.inter(
                        color: MobileColors.darkText,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Icon(
                        Icons.close_rounded,
                        color: MobileColors.darkText3,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: VisualTimelineWidget(
                    title: 'Order #${DateTime.now().millisecondsSinceEpoch}',
                    subtitle:
                        'Estimated delivery: ${DateTime.now().add(const Duration(days: 5)).toString().split(' ')[0]}',
                    steps: [
                      TimelineStep(
                        title: 'Order Placed',
                        description: 'Your order has been confirmed',
                        timestamp: '${DateTime.now().toString().split('.')[0]}',
                        status: TimelineStatus.completed,
                        actorName: 'System',
                        actionLabel: 'View Receipt',
                      ),
                      TimelineStep(
                        title: 'Processing',
                        description: 'Your items are being prepared',
                        timestamp: 'Processing...',
                        status: TimelineStatus.inProgress,
                        actorName: 'Gym Staff',
                        actorAvatar: 'https://i.pravatar.cc/150?img=1',
                        actionLabel: 'Contact',
                      ),
                      TimelineStep(
                        title: 'Ready for Pickup',
                        description: 'Your order is ready at the front desk',
                        timestamp: 'Pending...',
                        status: TimelineStatus.pending,
                        actorName: 'Front Desk',
                      ),
                      TimelineStep(
                        title: 'Picked Up',
                        description: 'Package has been collected',
                        timestamp: 'Pending...',
                        status: TimelineStatus.pending,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Category Pill ─────────────────────────────────────────
class _CategoryPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.label,
    required this.icon,
    this.isActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? MobileColors.primary : MobileColors.darkSurface2,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isActive ? MobileColors.primary : MobileColors.darkBorder,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: MobileColors.primary.withValues(alpha: 0.2),
                    blurRadius: 12,
                    spreadRadius: -2,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive
                  ? MobileColors.darkTextOnPrimary
                  : MobileColors.darkText3,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                color: isActive
                    ? MobileColors.darkTextOnPrimary
                    : MobileColors.darkText3,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Product Card (Pillar 4: Enhanced with ratings & discounts) ─────────────
class _ProductCard extends StatelessWidget {
  final MobileProduct product;
  final AppLocalizations l10n;
  final VoidCallback onAddToCart;
  final VoidCallback? onToggleWishlist;
  final bool isWishlisted;

  const _ProductCard({
    required this.product,
    required this.l10n,
    required this.onAddToCart,
    this.onToggleWishlist,
    this.isWishlisted = false,
  });

  CardCategory _mapCategory(String category) {
    switch (category) {
      case 'supplements':
        return CardCategory.shop;
      case 'apparel':
        return CardCategory.shop;
      case 'accessories':
        return CardCategory.shop;
      default:
        return CardCategory.shop;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'supplements':
        return Icons.science_rounded;
      case 'apparel':
        return Icons.checkroom_rounded;
      case 'accessories':
        return Icons.backpack_rounded;
      default:
        return Icons.shopping_bag_rounded;
    }
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating.floor()
              ? Icons.star_rounded
              : Icons.star_border_rounded,
          color: Colors.amber,
          size: 14,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Use actual product data
    final hasDiscount = false;
    final discountPrice = product.price;
    final rating =
        (product.id.hashCode % 20) / 4.0 + 3.0; // Random 3.0-5.0 rating

    return Container(
      decoration: BoxDecoration(
        color: MobileColors.darkSurface2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: MobileColors.darkBorder.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image Area
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                // Background gradient based on category
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        MobileColors.primary.withValues(alpha: 0.1),
                        MobileColors.info.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(19),
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      _categoryIcon(product.category),
                      color: MobileColors.primary.withValues(alpha: 0.6),
                      size: 48,
                    ),
                  ),
                ),
                // Discount Badge
                if (hasDiscount)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [MobileColors.danger, Color(0xFFFF8A80)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '-20%',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                // Wishlist Button
                if (onToggleWishlist != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () {
                        HapticHelper.light();
                        onToggleWishlist!();
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: MobileColors.darkBg.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isWishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isWishlisted
                              ? MobileColors.danger
                              : MobileColors.darkText2,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Product Info
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Name
                      Text(
                        product.name,
                        style: GoogleFonts.inter(
                          color: MobileColors.darkText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Rating
                      Row(
                        children: [
                          _buildRatingStars(rating),
                          const SizedBox(width: 4),
                          Text(
                            rating.toStringAsFixed(1),
                            style: GoogleFonts.inter(
                              color: MobileColors.darkText3,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Price & Add Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hasDiscount) ...[
                            Text(
                              '\$${product.price.toStringAsFixed(0)}',
                              style: GoogleFonts.inter(
                                color: MobileColors.darkText3,
                                fontSize: 11,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                          Text(
                            '\$${(hasDiscount ? discountPrice : product.price).toStringAsFixed(0)}',
                            style: GoogleFonts.inter(
                              color: MobileColors.primary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      // Add to Cart Button
                      GestureDetector(
                        onTap: onAddToCart,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                MobileColors.primary,
                                MobileColors.primaryMuted,
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: MobileColors.primary.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: MobileColors.darkTextOnPrimary,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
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

// ─── Cart Item Model ───────────────────────────────────────
class ShopCartItem {
  final MobileProduct product;
  final int quantity;
  const ShopCartItem({required this.product, required this.quantity});
}
