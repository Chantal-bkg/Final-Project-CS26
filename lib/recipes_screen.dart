import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_catalog_service.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'favorites_service.dart';
import 'recipe_detail_screen.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FavoritesService _favoritesService = FavoritesService();
  final AppCatalogService _catalogService = AppCatalogService();
  String _selectedCategory = 'Toutes';
  String _searchQuery = '';
  Set<String> _favoriteRecipeIds = {};
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFavorites();
  }

  void _onScroll() {
    final nextOffset = _scrollController.offset;
    if ((nextOffset - _scrollOffset).abs() > 5) {
      setState(() => _scrollOffset = nextOffset);
    }
  }

  Future<void> _loadFavorites() async {
    final favoriteIds = await _favoritesService.getFavoriteRecipeIds();
    if (!mounted) return;
    setState(() {
      _favoriteRecipeIds = favoriteIds.toSet();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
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
  Widget build(BuildContext context) {
    return DumuniScaffold(
      title: 'Recettes & Plats',
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            decoration: const BoxDecoration(
              color: AppColors.brandCanvas,
              border: Border(bottom: BorderSide(color: AppColors.brandLine)),
            ),
            child: Column(
              children: [
                DumuniSearchBar(
                  controller: _searchController,
                  hintText: 'Rechercher un plat...',
                  onChanged: (value) => setState(() => _searchQuery = value),
                  onClear: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: StreamBuilder<List<String>>(
                    stream: _catalogService.recipeCategories(),
                    builder: (context, snapshot) {
                      final categories = AppCatalogService.withAllOption(
                        snapshot.data ?? const [],
                      );
                      if (!categories.contains(_selectedCategory)) {
                        _selectedCategory = 'Toutes';
                      }
                      return DumuniFilterMenu(
                        label: 'Categorie',
                        value: _selectedCategory,
                        options: categories,
                        onSelected: (value) =>
                            setState(() => _selectedCategory = value),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildRecipesList()),
        ],
      ),
    );
  }

  Widget _buildRecipesList() {
    Query query = FirebaseFirestore.instance.collection('dishes');

    if (_selectedCategory != 'Toutes') {
      query = query.where('category', isEqualTo: _selectedCategory);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const DumuniSkeletonList();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const DumuniEmptyState(
            icon: Icons.restaurant_menu_rounded,
            title: 'Aucun plat trouvé',
            message:
                'Les recettes apparaîtront ici dès qu’un plat sera publié.',
          );
        }

        final dishes = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final name = (data['name'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery.toLowerCase());
        }).toList();

        if (dishes.isEmpty) {
          return const DumuniEmptyState(
            icon: Icons.search_off_rounded,
            title: 'Aucun résultat',
            message: 'Essayez un autre nom de plat ou retirez le filtre actif.',
          );
        }

        return ListView.separated(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: dishes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final data = Map<String, dynamic>.from(
                dishes[index].data() as Map<String, dynamic>);
            data['id'] = dishes[index].id;
            return _buildRecipeCard(data, index);
          },
        );
      },
    );
  }

  Widget _buildRecipeCard(Map<String, dynamic> recipe, int index) {
    final recipeId = recipe['id'].toString();
    final isFavorite = _favoriteRecipeIds.contains(recipeId);
    final imageUrl = recipe['image'] ?? '';

    return _RevealItem(
      delayMs: 60 * (index + 1),
      child: DumuniCard(
        onTap: () {
          _hapticTap();
          _openPremium(RecipeDetailScreen(recipe: recipe));
        },
        child: Semantics(
          button: true,
          label:
              'Ouvrir la recette ${(recipe['name'] ?? 'Nom du plat').toString()}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadius.radius16)),
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: _ParallaxImage(
                        imageUrl: imageUrl.toString(),
                        scrollOffset: _scrollOffset,
                        depth: 7 + (index % 3) * 2,
                        fallback: const _RecipePlaceholder(),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.brandInk.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        recipe['category'] ?? 'Plat',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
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
                      onPressed: () => _toggleRecipeFavorite(recipe),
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
                            recipe['name'] ?? 'Nom du plat',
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
                          '${recipe['price'] ?? 0} FCFA',
                          style: const TextStyle(
                            color: AppColors.brandGold,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      recipe['description'] ??
                          'Une spécialité à découvrir dans l’écosystème DumuniFaso.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.brandMuted,
                          fontSize: 13,
                          height: 1.35),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded,
                            size: 17, color: AppColors.brandPrimary),
                        const SizedBox(width: 4),
                        Text(
                          '${recipe['preparationTime'] ?? 20} min',
                          style: const TextStyle(
                              color: AppColors.brandInk,
                              fontSize: 12,
                              fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        const Icon(Icons.star_rounded,
                            size: 17, color: AppColors.brandGold),
                        const SizedBox(width: 4),
                        const Text('4.5',
                            style: TextStyle(
                                color: AppColors.brandInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w800)),
                      ],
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

  Future<void> _toggleRecipeFavorite(Map<String, dynamic> recipe) async {
    final recipeId = recipe['id'].toString();
    final isFavorite = _favoriteRecipeIds.contains(recipeId);

    try {
      await _favoritesService.toggleRecipeFavorite(
          recipeId, recipe['name'] ?? 'Plat');
      if (!mounted) return;
      setState(() {
        if (isFavorite) {
          _favoriteRecipeIds.remove(recipeId);
        } else {
          _favoriteRecipeIds.add(recipeId);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(isFavorite
                ? 'Recette retirée des favoris'
                : 'Recette ajoutée aux favoris')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Impossible de modifier les favoris pour le moment.')),
      );
    }
  }
}

class _RecipePlaceholder extends StatelessWidget {
  const _RecipePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.brandPrimarySoft,
      child: const Center(
        child: Icon(Icons.restaurant_rounded,
            size: 44, color: AppColors.brandPrimary),
      ),
    );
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
