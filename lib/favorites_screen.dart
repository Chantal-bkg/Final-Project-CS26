import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'app_widgets.dart';
import 'favorites_service.dart';
import 'recipe_detail_screen.dart';
import 'recipes_screen.dart';
import 'restaurant_detail_screen.dart';
import 'restaurants_screen.dart';
import 'tutorial_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with SingleTickerProviderStateMixin {
  final FavoritesService _favoritesService = FavoritesService();
  late final TabController _tabController;
  String _selectedStatus = 'Tout';

  static const List<String> _statuses = [
    'Tout',
    'A tester',
    'Aime',
    'Deja goute',
    'A cuisiner',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return DumuniScaffold(
        title: 'Ma collection',
        body: DumuniEmptyState(
          icon: Icons.favorite_border_rounded,
          title: 'Connectez-vous pour collectionner',
          message:
              'Sauvegardez vos restaurants, plats et cours favoris pour construire un vrai carnet culinaire.',
          actionLabel: 'Explorer',
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RestaurantsScreen()),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      appBar: AppBar(
        title: const Text('Ma collection'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.brandPrimary,
          indicatorWeight: 3,
          labelColor: AppColors.brandInk,
          unselectedLabelColor: AppColors.brandMuted,
          tabs: const [
            Tab(text: 'Plats'),
            Tab(text: 'Restaurants'),
            Tab(text: 'Cours'),
          ],
        ),
      ),
      body: StreamBuilder<Map<String, dynamic>>(
        stream: _favoritesService.streamFavorites(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const DumuniSkeletonList(itemCount: 4);
          }

          final data = snapshot.data ??
              <String, dynamic>{
                'recipes': <String>[],
                'restaurants': <String>[],
                'tutorials': <String>[],
              };
          final recipeIds = List<String>.from(data['recipes'] ?? const []);
          final restaurantIds =
              List<String>.from(data['restaurants'] ?? const []);
          final tutorialIds = List<String>.from(data['tutorials'] ?? const []);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: _CollectionHero(
                  recipeCount: recipeIds.length,
                  restaurantCount: restaurantIds.length,
                  tutorialCount: tutorialIds.length,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DumuniFilterChips(
                  options: _statuses,
                  selected: _selectedStatus,
                  onSelected: (value) => setState(() => _selectedStatus = value),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _FavoritesCollectionList(
                      emptyIcon: Icons.restaurant_menu_rounded,
                      emptyTitle: 'Aucun plat sauvegarde',
                      emptyMessage:
                          'Ajoutez des recettes pour preparer votre prochaine degustation ou cuisiner chez vous.',
                      suggestionTitle: 'Continuez la decouverte',
                      suggestionMessage:
                          'Passez d\'un plat a une reservation en un geste.',
                      emptyActionLabel: 'Voir les recettes',
                      onEmptyAction: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RecipesScreen()),
                      ),
                      future: _fetchCollection(
                        ids: recipeIds,
                        collection: 'dishes',
                        type: _CollectionType.recipe,
                      ),
                    ),
                    _FavoritesCollectionList(
                      emptyIcon: Icons.storefront_rounded,
                      emptyTitle: 'Aucun restaurant sauvegarde',
                      emptyMessage:
                          'Conservez vos adresses a tester, vos coups de coeur et les lieux a revisiter.',
                      suggestionTitle: 'Pour vos prochaines sorties',
                      suggestionMessage:
                          'Vos favoris peuvent devenir votre prochain menu du jour ou votre prochaine reservation.',
                      emptyActionLabel: 'Voir les restaurants',
                      onEmptyAction: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RestaurantsScreen(),
                        ),
                      ),
                      future: _fetchCollection(
                        ids: restaurantIds,
                        collection: 'profiles',
                        type: _CollectionType.restaurant,
                      ),
                    ),
                    _FavoritesCollectionList(
                      emptyIcon: Icons.school_rounded,
                      emptyTitle: 'Aucun cours sauvegarde',
                      emptyMessage:
                          'Gardez vos apprentissages culinaires a portee de main pour progresser a votre rythme.',
                      suggestionTitle: 'Faites monter votre niveau',
                      suggestionMessage:
                          'Associez vos cours favoris a des plats et des experiences reelles.',
                      emptyActionLabel: 'Explorer les cours',
                      onEmptyAction: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RecipesScreen()),
                      ),
                      future: _fetchCollection(
                        ids: tutorialIds,
                        collection: 'learning_tutorials',
                        type: _CollectionType.tutorial,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<List<_CollectionItem>> _fetchCollection({
    required List<String> ids,
    required String collection,
    required _CollectionType type,
  }) async {
    if (ids.isEmpty) return [];
    final store = FirebaseFirestore.instance;
    final items = <_CollectionItem>[];

    for (final id in ids) {
      final doc = await store.collection(collection).doc(id).get();
      if (doc.exists) {
        items.add(_CollectionItem(type: type, id: doc.id, data: doc.data()!));
      }
    }

    return items.where((item) => _matchesStatus(item)).toList();
  }

  bool _matchesStatus(_CollectionItem item) {
    if (_selectedStatus == 'Tout') return true;

    switch (_selectedStatus) {
      case 'A tester':
        return item.type == _CollectionType.restaurant;
      case 'Aime':
        return (item.data['rating'] as num?)?.toDouble() != null
            ? ((item.data['rating'] as num).toDouble() >= 4.5)
            : true;
      case 'Deja goute':
        return item.type == _CollectionType.restaurant ||
            item.type == _CollectionType.recipe;
      case 'A cuisiner':
        return item.type == _CollectionType.recipe ||
            item.type == _CollectionType.tutorial;
      default:
        return true;
    }
  }
}

enum _CollectionType { recipe, restaurant, tutorial }

class _CollectionItem {
  final _CollectionType type;
  final String id;
  final Map<String, dynamic> data;

  const _CollectionItem({
    required this.type,
    required this.id,
    required this.data,
  });
}

class _CollectionHero extends StatelessWidget {
  final int recipeCount;
  final int restaurantCount;
  final int tutorialCount;

  const _CollectionHero({
    required this.recipeCount,
    required this.restaurantCount,
    required this.tutorialCount,
  });

  @override
  Widget build(BuildContext context) {
    final total = recipeCount + restaurantCount + tutorialCount;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space20),
      decoration: BoxDecoration(
        gradient: AppGradients.surface,
        borderRadius: BorderRadius.circular(AppRadius.radius16),
        border: Border.all(color: AppColors.brandLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.brandPrimarySoft,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: const Text(
              'Retenir, tester, partager',
              style: TextStyle(
                color: AppColors.brandPrimaryDark,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          Text(
            total == 0
                ? 'Votre collection premium commence ici.'
                : '$total envies culinaires deja sauvegardees.',
            style: AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: AppSpacing.space8),
          const Text(
            'Transformez vos favoris en prochaines reservations, recettes a cuisiner et apprentissages utiles.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  label: 'Plats',
                  value: recipeCount.toString(),
                  color: AppColors.brandPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroMetric(
                  label: 'Restaurants',
                  value: restaurantCount.toString(),
                  color: AppColors.brandGold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroMetric(
                  label: 'Cours',
                  value: tutorialCount.toString(),
                  color: AppColors.brandLeaf,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _HeroMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: AppColors.brandLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.meta),
        ],
      ),
    );
  }
}

class _FavoritesCollectionList extends StatelessWidget {
  final Future<List<_CollectionItem>> future;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final String emptyActionLabel;
  final VoidCallback onEmptyAction;
  final String suggestionTitle;
  final String suggestionMessage;

  const _FavoritesCollectionList({
    required this.future,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.emptyActionLabel,
    required this.onEmptyAction,
    required this.suggestionTitle,
    required this.suggestionMessage,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<_CollectionItem>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const DumuniSkeletonList(itemCount: 3);
        }

        final items = snapshot.data ?? const <_CollectionItem>[];
        if (items.isEmpty) {
          return DumuniEmptyState(
            icon: emptyIcon,
            title: emptyTitle,
            message: emptyMessage,
            actionLabel: emptyActionLabel,
            onAction: onEmptyAction,
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          itemBuilder: (context, index) {
            if (index == items.length) {
              return DumuniCard(
                padding: const EdgeInsets.all(AppSpacing.space16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(suggestionTitle, style: AppTextStyles.cardTitle),
                    const SizedBox(height: 6),
                    Text(suggestionMessage, style: AppTextStyles.body),
                  ],
                ),
              );
            }

            final item = items[index];
            switch (item.type) {
              case _CollectionType.recipe:
                return _FavoriteRecipeCard(item: item);
              case _CollectionType.restaurant:
                return _FavoriteRestaurantCard(item: item);
              case _CollectionType.tutorial:
                return _FavoriteTutorialCard(item: item);
            }
          },
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemCount: items.length + 1,
        );
      },
    );
  }
}

class _FavoriteRecipeCard extends StatelessWidget {
  final _CollectionItem item;

  const _FavoriteRecipeCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final data = Map<String, dynamic>.from(item.data)..['id'] = item.id;
    final image = (data['image'] ?? '').toString();
    final name = (data['name'] ?? 'Plat').toString();
    final category = (data['category'] ?? 'Recette').toString();
    final price = data['price']?.toString() ?? '0';
    final prep = data['preparationTime'] ?? data['temps'] ?? 25;

    return DumuniCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: data)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.radius16),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: image.startsWith('http')
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const _ImageFallback(
                        icon: Icons.restaurant_menu_rounded,
                      ),
                    )
                  : const _ImageFallback(icon: Icons.restaurant_menu_rounded),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _TagChip(label: category, color: AppColors.brandPrimary),
                    const Spacer(),
                    Text('$price FCFA', style: AppTextStyles.price),
                  ],
                ),
                const SizedBox(height: 10),
                Text(name, style: AppTextStyles.cardTitle),
                const SizedBox(height: 6),
                Text(
                  'Ideal pour ${data['personnes'] ?? 4} personnes, pret en $prep min.',
                  style: AppTextStyles.body,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteRestaurantCard extends StatelessWidget {
  final _CollectionItem item;

  const _FavoriteRestaurantCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final data = Map<String, dynamic>.from(item.data)
      ..['id'] = item.id
      ..putIfAbsent('name', () => item.data['business_name']);
    final image = (data['image'] ?? '').toString();
    final rating = ((data['rating'] ?? 4.5) as num).toDouble();

    return DumuniCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RestaurantDetailScreen(restaurant: data),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.radius16),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: image.startsWith('http')
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const _ImageFallback(
                        icon: Icons.storefront_rounded,
                      ),
                    )
                  : const _ImageFallback(icon: Icons.storefront_rounded),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        (data['name'] ?? 'Restaurant').toString(),
                        style: AppTextStyles.cardTitle,
                      ),
                    ),
                    Text(
                      data['priceRange']?.toString() ?? 'FCFA',
                      style: AppTextStyles.price,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${data['specialty'] ?? 'Cuisine locale'} • ${data['city'] ?? 'Burkina Faso'}',
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: AppColors.brandGold,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: AppColors.brandInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _TagChip(
                      label: data['isOpen'] == false ? 'Ferme' : 'Ouvert',
                      color: data['isOpen'] == false
                          ? AppColors.brandDanger
                          : AppColors.brandLeaf,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteTutorialCard extends StatelessWidget {
  final _CollectionItem item;

  const _FavoriteTutorialCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final data = Map<String, dynamic>.from(item.data)..['id'] = item.id;
    final image = (data['image'] ?? '').toString();

    return DumuniCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TutorialDetailScreen(tutorial: data),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(AppRadius.radius16),
            ),
            child: SizedBox(
              width: 104,
              height: 104,
              child: image.startsWith('http')
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const _ImageFallback(
                        icon: Icons.school_rounded,
                      ),
                    )
                  : const _ImageFallback(icon: Icons.school_rounded),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TagChip(
                    label: (data['difficulty'] ?? 'Debutant').toString(),
                    color: AppColors.brandLeaf,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    (data['title'] ?? data['name'] ?? 'Cours culinaire')
                        .toString(),
                    style: AppTextStyles.cardTitle,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    (data['description'] ??
                            'Un cours a garder sous la main pour passer de la theorie a la pratique.')
                        .toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body,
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

class _TagChip extends StatelessWidget {
  final String label;
  final Color color;

  const _TagChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  final IconData icon;

  const _ImageFallback({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.brandPrimarySoft,
      child: Center(
        child: Icon(icon, size: 36, color: AppColors.brandPrimaryDark),
      ),
    );
  }
}
