import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_catalog_service.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'favorites_service.dart';
import 'restaurant_detail_screen.dart';

class RestaurantsScreen extends StatefulWidget {
  final VoidCallback? onBackPressed;

  const RestaurantsScreen({
    super.key,
    this.onBackPressed,
  });

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FavoritesService _favoritesService = FavoritesService();
  final AppCatalogService _catalogService = AppCatalogService();
  String _selectedCity = 'Toutes';
  String _selectedSpecialty = 'Toutes';
  String _searchQuery = '';
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final nextOffset = _scrollController.offset;
    if ((nextOffset - _scrollOffset).abs() > 5) {
      setState(() => _scrollOffset = nextOffset);
    }
  }

  Future<void> _hapticTap() async {
    await HapticFeedback.selectionClick();
  }

  void _openPremium(Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          final curve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(curve),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  Widget build(BuildContext context) {
    final canGoBack = Navigator.of(context).canPop();
    final shouldShowBackButton = canGoBack || widget.onBackPressed != null;

    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 210,
            pinned: true,
            backgroundColor: AppColors.brandPrimaryDark,
            foregroundColor: Colors.white,
            leading: shouldShowBackButton
                ? IconButton(
                    tooltip: 'Retour',
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () {
                      if (canGoBack) {
                        Navigator.of(context).maybePop();
                        return;
                      }
                      widget.onBackPressed?.call();
                    },
                  )
                : null,
            title: const Text(
              'Restaurants',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    'https://images.unsplash.com/photo-1514362545857-3bc16c4c7d1b?w=1000',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: AppColors.brandPrimaryDark),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.brandInk.withValues(alpha: 0.14),
                          AppColors.brandInk.withValues(alpha: 0.72),
                        ],
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 20,
                    right: 20,
                    bottom: 24,
                    child: Text(
                      'Trouvez une table, un menu du jour ou une adresse qui sert votre plat.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        height: 1.12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _RestaurantFilterHeader(
              child: Column(
                children: [
                  DumuniSearchBar(
                    controller: _searchController,
                    hintText: 'Rechercher un restaurant...',
                    onChanged: (value) => setState(() => _searchQuery = value),
                    onClear: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<List<String>>(
                    stream: _catalogService.restaurantCities(),
                    builder: (context, citySnapshot) {
                      final cityOptions = AppCatalogService.withAllOption(
                        citySnapshot.data ?? const [],
                      );
                      if (!cityOptions.contains(_selectedCity)) {
                        _selectedCity = 'Toutes';
                      }
                      return StreamBuilder<List<String>>(
                        stream: _catalogService.restaurantSpecialties(),
                        builder: (context, specialtySnapshot) {
                          final specialtyOptions =
                              AppCatalogService.withAllOption(
                            specialtySnapshot.data ?? const [],
                          );
                          if (!specialtyOptions.contains(_selectedSpecialty)) {
                            _selectedSpecialty = 'Toutes';
                          }
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                DumuniFilterMenu(
                                  label: 'Ville',
                                  value: _selectedCity,
                                  options: cityOptions,
                                  onSelected: (value) =>
                                      setState(() => _selectedCity = value),
                                ),
                                const SizedBox(width: 10),
                                DumuniFilterMenu(
                                  label: 'Specialite',
                                  value: _selectedSpecialty,
                                  options: specialtyOptions,
                                  onSelected: (value) => setState(
                                    () => _selectedSpecialty = value,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            sliver: _buildRestaurantsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantsList() {
    Query query = FirebaseFirestore.instance.collection('profiles');

    if (_selectedCity != 'Toutes') {
      query = query.where('city', isEqualTo: _selectedCity);
    }
    if (_selectedSpecialty != 'Toutes') {
      query = query.where('specialty', isEqualTo: _selectedSpecialty);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverFillRemaining(child: DumuniSkeletonList());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SliverFillRemaining(
            child: DumuniEmptyState(
              icon: Icons.restaurant_menu_rounded,
              title: 'Aucun restaurant trouvé',
              message:
                  'Essayez une autre ville ou spécialité pour relancer la découverte.',
            ),
          );
        }

        final restaurants = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['business_name'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery.toLowerCase());
        }).toList();

        if (restaurants.isEmpty) {
          return const SliverFillRemaining(
            child: DumuniEmptyState(
              icon: Icons.search_off_rounded,
              title: 'Aucun résultat',
              message: 'Modifiez la recherche ou retirez un filtre.',
            ),
          );
        }

        return SliverList.separated(
          itemBuilder: (context, index) {
            final data = Map<String, dynamic>.from(
                restaurants[index].data() as Map<String, dynamic>);
            data['id'] = restaurants[index].id;
            data['name'] = data['business_name'];
            return _RestaurantCard(
              restaurant: data,
              favoritesService: _favoritesService,
              scrollOffset: _scrollOffset,
              index: index,
              onOpen: (restaurantData) async {
                await _hapticTap();
                _openPremium(
                    RestaurantDetailScreen(restaurant: restaurantData));
              },
            );
          },
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemCount: restaurants.length,
        );
      },
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  final Map<String, dynamic> restaurant;
  final FavoritesService favoritesService;
  final double scrollOffset;
  final int index;
  final ValueChanged<Map<String, dynamic>> onOpen;

  const _RestaurantCard({
    required this.restaurant,
    required this.favoritesService,
    required this.scrollOffset,
    required this.index,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = restaurant['image'] ?? '';
    final name = restaurant['name'] ?? 'Restaurant';
    final rating = (restaurant['rating'] ?? 4.5).toDouble();
    final reviews = restaurant['reviews'] ?? 24;
    final specialty = restaurant['specialty'] ?? 'Plats locaux';
    final city = restaurant['city'] ?? restaurant['location'] ?? 'Burkina Faso';
    final isOpen = restaurant['isOpen'] ?? true;

    return _RevealItem(
      delayMs: 55 * (index + 1),
      child: StreamBuilder<Map<String, dynamic>>(
        stream: favoritesService.streamFavorites(),
        builder: (context, snapshot) {
          final restaurants =
              List<String>.from(snapshot.data?['restaurants'] ?? []);
          final isFavorite = restaurants.contains(restaurant['id'].toString());

          return DumuniCard(
            onTap: () => onOpen(restaurant),
            child: Semantics(
              button: true,
              label: 'Ouvrir le restaurant $name',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadius.radius16)),
                        child: AspectRatio(
                          aspectRatio: 16 / 10,
                          child: _ParallaxImage(
                            imageUrl: imageUrl.toString(),
                            scrollOffset: scrollOffset,
                            depth: 8 + (index % 3) * 2,
                            fallback: const _RestaurantPlaceholder(),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: _StatusBadge(isOpen: isOpen),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: IconButton.filledTonal(
                          tooltip: isFavorite
                              ? 'Retirer des favoris'
                              : 'Ajouter aux favoris',
                          style: IconButton.styleFrom(
                            backgroundColor:
                                AppColors.brandSurface.withValues(alpha: 0.92),
                          ),
                          onPressed: () {
                            favoritesService.toggleRestaurantFavorite(
                                restaurant['id'].toString(), name);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(isFavorite
                                      ? 'Restaurant retiré des favoris'
                                      : 'Restaurant ajouté aux favoris')),
                            );
                          },
                          icon: AnimatedScale(
                            scale: isFavorite ? 1.08 : 1,
                            duration: const Duration(milliseconds: 140),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isFavorite
                                  ? AppColors.brandDanger
                                  : AppColors.brandPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.brandInk,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  height: 1.18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              restaurant['priceRange'] ?? 'FCFA',
                              style: const TextStyle(
                                color: AppColors.brandGold,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$specialty • $city',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.brandMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                size: 18, color: AppColors.brandGold),
                            const SizedBox(width: 4),
                            Text(
                              '$rating ($reviews avis)',
                              style: const TextStyle(
                                color: AppColors.brandInk,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            const Text(
                              'Voir menu',
                              style: TextStyle(
                                color: AppColors.brandPrimaryDark,
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.chevron_right_rounded,
                                size: 18, color: AppColors.brandPrimaryDark),
                          ],
                        ),
                      ],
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

class _StatusBadge extends StatelessWidget {
  final bool isOpen;

  const _StatusBadge({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isOpen ? AppColors.brandLeafSoft : const Color(0xFFFDECEA),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        isOpen ? 'Ouvert' : 'Fermé',
        style: TextStyle(
          color: isOpen ? AppColors.brandLeaf : AppColors.brandDanger,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _RestaurantPlaceholder extends StatelessWidget {
  const _RestaurantPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.brandPrimarySoft,
      child: const Center(
        child: Icon(Icons.restaurant_menu_rounded,
            size: 44, color: AppColors.brandPrimary),
      ),
    );
  }
}

class _RestaurantFilterHeader extends SliverPersistentHeaderDelegate {
  final Widget child;

  const _RestaurantFilterHeader({required this.child});

  @override
  double get minExtent => 152;

  @override
  double get maxExtent => 152;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.brandCanvas,
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: AppColors.brandInk.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _RestaurantFilterHeader oldDelegate) {
    return oldDelegate.child != child;
  }
}

class _RevealItem extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const _RevealItem({
    required this.child,
    this.delayMs = 0,
  });

  @override
  State<_RevealItem> createState() => _RevealItemState();
}

class _RevealItemState extends State<_RevealItem> {
  bool _visible = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(Duration(milliseconds: widget.delayMs), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.06),
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class _ParallaxImage extends StatelessWidget {
  final String imageUrl;
  final double scrollOffset;
  final double depth;
  final Widget fallback;

  const _ParallaxImage({
    required this.imageUrl,
    required this.scrollOffset,
    required this.depth,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (!imageUrl.startsWith('http')) return fallback;
    final shift = ((scrollOffset * 0.05) % (depth * 2)) - depth;
    return ClipRect(
      child: Transform.translate(
        offset: Offset(0, shift),
        child: SizedBox.expand(
          child: Image.network(
            imageUrl,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          ),
        ),
      ),
    );
  }
}
