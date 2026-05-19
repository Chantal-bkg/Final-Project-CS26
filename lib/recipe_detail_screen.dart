import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';
import 'app_widgets.dart';
import 'favorites_service.dart';
import 'restaurant_detail_screen.dart';
import 'restaurants_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Map<String, dynamic> recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final FavoritesService _favoritesService = FavoritesService();

  bool _isFavorite = false;
  int _servings = 4;
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _servings = widget.recipe['personnes'] ?? 4;
    _checkIfFavorite();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final next = _scrollController.offset;
    if ((next - _scrollOffset).abs() > 5) {
      setState(() => _scrollOffset = next);
    }
  }

  Future<void> _hapticTap() async {
    await HapticFeedback.selectionClick();
  }

  Future<void> _hapticAction() async {
    await HapticFeedback.lightImpact();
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

  Future<void> _checkIfFavorite() async {
    final isFav = await _favoritesService
        .isRecipeFavorite(widget.recipe['id'].toString());
    if (!mounted) return;
    setState(() => _isFavorite = isFav);
  }

  Future<void> _toggleFavorite() async {
    final recipeId = widget.recipe['id'].toString();
    final recipeName =
        widget.recipe['name'] ?? widget.recipe['nom'] ?? 'Plat traditionnel';

    try {
      await _favoritesService.toggleRecipeFavorite(recipeId, recipeName);
      if (!mounted) return;
      setState(() => _isFavorite = !_isFavorite);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite
                ? 'Plat ajoute a votre collection'
                : 'Plat retire de votre collection',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible de modifier les favoris: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildHero(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(),
                  const SizedBox(height: AppSpacing.space20),
                  _buildJourneyCard(),
                  const SizedBox(height: AppSpacing.space20),
                  _buildIngredientsCard(),
                  const SizedBox(height: AppSpacing.space20),
                  _buildStepsCard(),
                  const SizedBox(height: AppSpacing.space20),
                  _buildSuggestedRestaurants(),
                  const SizedBox(height: AppSpacing.space20),
                  _buildShareExperienceCard(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildHero() {
    final imageUrl = (widget.recipe['image'] ?? '').toString();
    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      backgroundColor: AppColors.brandPrimaryDark,
      foregroundColor: Colors.white,
      actions: [
        Semantics(
          button: true,
          label: _isFavorite
              ? 'Retirer ce plat des favoris'
              : 'Ajouter ce plat aux favoris',
          child: IconButton(
            tooltip: 'Ajouter aux favoris',
            icon: Icon(
              _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: _isFavorite ? Colors.white : Colors.white,
            ),
            onPressed: _toggleFavorite,
          ),
        ),
        Semantics(
          button: true,
          label: 'Copier le nom du plat',
          child: IconButton(
            tooltip: 'Partager',
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: _shareRecipe,
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            imageUrl.startsWith('http')
                ? _ParallaxImage(
                    imageUrl: imageUrl,
                    scrollOffset: _scrollOffset,
                    depth: 10,
                    fallback: _heroFallback(),
                  )
                : _heroFallback(),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.brandInk.withValues(alpha: 0.10),
                    AppColors.brandInk.withValues(alpha: 0.58),
                    AppColors.brandPrimary.withValues(alpha: 0.24),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroBadge(
                    text: (widget.recipe['category'] ?? 'Plat signature')
                        .toString(),
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  Text(
                    (widget.recipe['name'] ?? widget.recipe['nom'] ?? 'Plat')
                        .toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  Text(
                    (widget.recipe['description'] ??
                            'Un plat local a comprendre, cuisiner et retrouver en restaurant.')
                        .toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.86),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroFallback() {
    return Container(
      decoration: const BoxDecoration(gradient: AppGradients.cta),
      child: const Center(
        child: Icon(
          Icons.restaurant_menu_rounded,
          size: 84,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    final difficulty = (widget.recipe['difficulte'] ??
            widget.recipe['difficulty'] ??
            'Moyenne')
        .toString();
    final totalTime =
        widget.recipe['temps'] ?? widget.recipe['preparationTime'] ?? 30;
    final price = widget.recipe['price'] ?? 0;
    final rating = ((widget.recipe['note'] ?? 4.6) as num).toDouble();

    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(
                icon: Icons.schedule_rounded,
                label: '$totalTime min',
                color: AppColors.brandPrimary,
              ),
              _InfoChip(
                icon: Icons.local_fire_department_rounded,
                label: difficulty,
                color: AppColors.brandLeaf,
              ),
              _InfoChip(
                icon: Icons.people_alt_rounded,
                label: '$_servings portions',
                color: AppColors.brandInfo,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            children: [
              _MetricTile(
                icon: Icons.star_rounded,
                title: rating.toStringAsFixed(1),
                subtitle: 'avis positifs',
                accent: AppColors.brandGold,
              ),
              const SizedBox(width: 12),
              _MetricTile(
                icon: Icons.payments_rounded,
                title: '$price FCFA',
                subtitle: 'prix indicatif',
                accent: AppColors.brandGold,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyCard() {
    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Du plat a l\'experience', style: AppTextStyles.cardTitle),
          const SizedBox(height: AppSpacing.space8),
          const Text(
            'Lisez la recette, trouvez un restaurant qui la sert puis sauvegardez votre coup de coeur dans votre collection.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            children: const [
              Expanded(
                child: _JourneyStep(
                  index: '1',
                  label: 'Comprendre',
                  icon: Icons.menu_book_rounded,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _JourneyStep(
                  index: '2',
                  label: 'Trouver',
                  icon: Icons.storefront_rounded,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _JourneyStep(
                  index: '3',
                  label: 'Reserver',
                  icon: Icons.calendar_month_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsCard() {
    final ingredients =
        List<dynamic>.from(widget.recipe['ingredients'] ?? const []);

    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Ingredients',
                  style: AppTextStyles.cardTitle,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.brandPrimarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _servings > 1
                          ? () => setState(() => _servings--)
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                      color: AppColors.brandPrimaryDark,
                    ),
                    Text(
                      '$_servings',
                      style: const TextStyle(
                        color: AppColors.brandInk,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _servings++),
                      icon: const Icon(Icons.add_rounded),
                      color: AppColors.brandPrimaryDark,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          if (ingredients.isEmpty)
            const Text(
              'La liste complete des ingredients sera ajoutee prochainement.',
              style: AppTextStyles.body,
            )
          else
            ...ingredients.map(
              (ingredient) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space12),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.space12),
                  decoration: BoxDecoration(
                    color: AppColors.brandCanvas,
                    borderRadius: BorderRadius.circular(AppRadius.radius12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColors.brandLeaf,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radius8),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space12),
                      Expanded(
                        child: Text(
                          ingredient.toString(),
                          style: AppTextStyles.body,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStepsCard() {
    final steps = List<dynamic>.from(widget.recipe['etapes'] ?? const []);

    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Preparation', style: AppTextStyles.cardTitle),
          const SizedBox(height: AppSpacing.space8),
          const Text(
            'Une progression claire, mobile-first et facile a suivre depuis la cuisine.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.space16),
          if (steps.isEmpty)
            const Text(
              'Les etapes detaillees arrivent bientot sur cette fiche.',
              style: AppTextStyles.body,
            )
          else
            ...steps.asMap().entries.map(
                  (entry) => Padding(
                    padding: EdgeInsets.only(
                      bottom: entry.key == steps.length - 1 ? 0 : 16,
                    ),
                    child: _StepTile(
                      index: entry.key + 1,
                      text: entry.value.toString(),
                      isLast: entry.key == steps.length - 1,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildSuggestedRestaurants() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ou le deguster', style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.space8),
        const Text(
          'Des restaurants a consulter juste apres la recette pour passer a l\'action.',
          style: AppTextStyles.body,
        ),
        const SizedBox(height: AppSpacing.space12),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('profiles')
              .limit(4)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const DumuniSkeletonList(itemCount: 2);
            }

            final docs = snapshot.data!.docs;
            if (docs.isEmpty) {
              return DumuniCard(
                padding: const EdgeInsets.all(AppSpacing.space16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Aucun restaurant suggere pour le moment.',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    DumuniSecondaryButton(
                      label: 'Voir tous les restaurants',
                      icon: Icons.storefront_rounded,
                      onPressed: () {
                        _hapticTap();
                        _openPremium(const RestaurantsScreen());
                      },
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: docs.map((doc) {
                final restaurant = Map<String, dynamic>.from(
                  doc.data() as Map<String, dynamic>,
                )
                  ..['id'] = doc.id
                  ..putIfAbsent(
                      'name', () => (doc.data() as Map)['business_name']);

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space12),
                  child: DumuniCard(
                    onTap: () {
                      _hapticTap();
                      _openPremium(
                          RestaurantDetailScreen(restaurant: restaurant));
                    },
                    padding: const EdgeInsets.all(AppSpacing.space16),
                    child: Semantics(
                      button: true,
                      label:
                          'Ouvrir le restaurant ${(restaurant['name'] ?? 'Restaurant').toString()}',
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.brandPrimarySoft,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radius12),
                            ),
                            child: const Icon(
                              Icons.storefront_rounded,
                              color: AppColors.brandPrimaryDark,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (restaurant['name'] ?? 'Restaurant')
                                      .toString(),
                                  style: AppTextStyles.cardTitle,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${restaurant['specialty'] ?? 'Cuisine locale'} • ${restaurant['city'] ?? 'Burkina Faso'}',
                                  style: AppTextStyles.meta,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.brandMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildShareExperienceCard() {
    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Et apres ?', style: AppTextStyles.cardTitle),
          const SizedBox(height: AppSpacing.space8),
          const Text(
            'Sauvegardez ce plat, trouvez une table puis racontez votre experience dans la communaute.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            children: [
              Expanded(
                child: DumuniSecondaryButton(
                  label: 'Copier le nom',
                  icon: Icons.copy_rounded,
                  onPressed: _copyRecipeName,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DumuniPrimaryButton(
                  label: 'Voir les adresses',
                  icon: Icons.storefront_rounded,
                  onPressed: () {
                    _hapticAction();
                    _openPremium(const RestaurantsScreen());
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.brandSurface,
          border: const Border(top: BorderSide(color: AppColors.brandLine)),
          boxShadow: AppShadows.floating,
        ),
        child: Row(
          children: [
            Expanded(
              child: DumuniSecondaryButton(
                label: 'Liste de courses',
                icon: Icons.shopping_basket_rounded,
                onPressed: _copyRecipeName,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DumuniPrimaryButton(
                label: 'Trouver ce plat',
                icon: Icons.restaurant_menu_rounded,
                onPressed: () {
                  _hapticAction();
                  _openPremium(const RestaurantsScreen());
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareRecipe() {
    _hapticTap();
    final recipeName =
        (widget.recipe['name'] ?? widget.recipe['nom'] ?? 'Plat').toString();
    Clipboard.setData(ClipboardData(text: recipeName));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Nom du plat copie: $recipeName')),
    );
  }

  void _copyRecipeName() {
    _hapticTap();
    final recipeName =
        (widget.recipe['name'] ?? widget.recipe['nom'] ?? 'Plat').toString();
    Clipboard.setData(ClipboardData(text: recipeName));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$recipeName ajoute a votre pense-bete')),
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
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          ),
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  final String text;

  const _HeroBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;

  const _MetricTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.space16),
        decoration: BoxDecoration(
          color: AppColors.brandCanvas,
          borderRadius: BorderRadius.circular(AppRadius.radius12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent, size: 20),
            const SizedBox(height: 8),
            Text(title, style: AppTextStyles.cardTitle),
            const SizedBox(height: 2),
            Text(subtitle, style: AppTextStyles.meta),
          ],
        ),
      ),
    );
  }
}

class _JourneyStep extends StatelessWidget {
  final String index;
  final String label;
  final IconData icon;

  const _JourneyStep({
    required this.index,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space12),
      decoration: BoxDecoration(
        color: AppColors.brandCanvas,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.brandPrimarySoft,
            child: Text(
              index,
              style: const TextStyle(
                color: AppColors.brandPrimaryDark,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Icon(icon, color: AppColors.brandPrimaryDark, size: 20),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.brandInk,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final int index;
  final String text;
  final bool isLast;

  const _StepTile({
    required this.index,
    required this.text,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGradients.cta,
              ),
              child: Center(
                child: Text(
                  '$index',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 54,
                color: AppColors.brandLine,
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.space12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.space16),
            decoration: BoxDecoration(
              color: AppColors.brandCanvas,
              borderRadius: BorderRadius.circular(AppRadius.radius12),
            ),
            child: Text(text, style: AppTextStyles.body),
          ),
        ),
      ],
    );
  }
}
