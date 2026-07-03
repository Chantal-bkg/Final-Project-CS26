import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';
import 'app_widgets.dart';
import 'chat_room_screen.dart';
import 'chat_service.dart';
import 'favorites_service.dart';
import 'menu_qr_scanner_screen.dart';
import 'recipe_detail_screen.dart';
import 'reservation_screen.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final Map<String, dynamic> restaurant;

  const RestaurantDetailScreen({super.key, required this.restaurant});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  final FavoritesService _favoritesService = FavoritesService();
  String? _currentUserRole;
  bool _isFavorite = false;
  int _selectedImageIndex = 0;
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadUserRole();
    _checkFavorite();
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

  Future<void> _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    if (!mounted) return;
    setState(() => _currentUserRole = doc.data()?['role']?.toString());
  }

  Future<void> _checkFavorite() async {
    final isFavorite = await _favoritesService
        .isRestaurantFavorite(widget.restaurant['id'].toString());
    if (!mounted) return;
    setState(() => _isFavorite = isFavorite);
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
                  _buildIdentityCard(),
                  const SizedBox(height: AppSpacing.space20),
                  _buildQuickActionCard(),
                  const SizedBox(height: AppSpacing.space20),
                  _buildTrustCard(),
                  const SizedBox(height: AppSpacing.space24),
                  _buildAssociatedDishes(),
                  const SizedBox(height: AppSpacing.space24),
                  _buildLocationAndServices(),
                  const SizedBox(height: AppSpacing.space24),
                  _buildExperienceCard(),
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
    final galleryData = widget.restaurant['gallery'];
    final gallery = galleryData is List && galleryData.isNotEmpty
        ? List<String>.from(galleryData)
        : [(widget.restaurant['image'] ?? '').toString()];

    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      backgroundColor: AppColors.brandPrimaryDark,
      foregroundColor: Colors.white,
      actions: [
        if (_currentUserRole != 'restaurant')
          Semantics(
            button: true,
            label: _isFavorite
                ? 'Retirer ce restaurant des favoris'
                : 'Ajouter ce restaurant aux favoris',
            child: IconButton(
              tooltip: 'Sauvegarder',
              icon: Icon(
                _isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
              ),
              onPressed: _toggleFavorite,
            ),
          ),
        Semantics(
          button: true,
          label: 'Copier le nom du restaurant',
          child: IconButton(
            tooltip: 'Partager',
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: _copyRestaurantName,
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              itemCount: gallery.length,
              onPageChanged: (index) =>
                  setState(() => _selectedImageIndex = index),
              itemBuilder: (_, index) {
                final image = gallery[index];
                return _ParallaxImage(
                  imageUrl: image,
                  scrollOffset: _scrollOffset,
                  depth: 8 + (index % 3) * 2,
                  fallback: _heroFallback(),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.brandInk.withValues(alpha: 0.10),
                    AppColors.brandInk.withValues(alpha: 0.54),
                    AppColors.brandPrimary.withValues(alpha: 0.24),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 26,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _HeroPill(
                        label: widget.restaurant['isOpen'] == false
                            ? 'Ferme'
                            : 'Ouvert maintenant',
                        color: widget.restaurant['isOpen'] == false
                            ? AppColors.brandDanger
                            : AppColors.brandLeaf,
                      ),
                      const SizedBox(width: 8),
                      const _HeroPill(
                        label: 'Mis a jour aujourd\'hui',
                        color: AppColors.brandGold,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    (widget.restaurant['name'] ??
                            widget.restaurant['business_name'] ??
                            'Restaurant')
                        .toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.restaurant['specialty'] ?? 'Cuisine locale'} • ${widget.restaurant['city'] ?? 'Burkina Faso'}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.84),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (gallery.length > 1)
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    gallery.length,
                    (index) => Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: _selectedImageIndex == index
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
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
        child: Icon(Icons.storefront_rounded, size: 84, color: Colors.white),
      ),
    );
  }

  Widget _buildIdentityCard() {
    final description = (widget.restaurant['description'] ??
            'Une adresse chaleureuse pour decouvrir, reserver et revenir facilement.')
        .toString();
    final rating = ((widget.restaurant['rating'] ?? 4.6) as num).toDouble();
    final reviews = widget.restaurant['reviews'] ?? 24;

    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoBadge(
                icon: Icons.payments_rounded,
                label: (widget.restaurant['priceRange'] ?? 'FCFA').toString(),
                color: AppColors.brandGold,
              ),
              _InfoBadge(
                icon: Icons.star_rounded,
                label: '${rating.toStringAsFixed(1)} • $reviews avis',
                color: AppColors.brandGold,
              ),
              _InfoBadge(
                icon: Icons.location_on_rounded,
                label: (widget.restaurant['city'] ?? 'Burkina Faso').toString(),
                color: AppColors.brandInfo,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Text(description, style: AppTextStyles.body),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard() {
    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space12),
      child: Row(
        children: [
          Expanded(
            child: _QuickActionButton(
              icon: Icons.restaurant_menu_rounded,
              label: 'Menu du jour',
              onTap: _openMenu,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _QuickActionButton(
              icon: Icons.phone_rounded,
              label: 'Contacter',
              onTap: _callRestaurant,
            ),
          ),
          if (_currentUserRole != 'restaurant') ...[
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Message',
                onTap: _startChat,
              ),
            ),
          ],
          const SizedBox(width: 8),
          Expanded(
            child: _QuickActionButton(
              icon: Icons.restaurant_menu_rounded,
              label: 'Réserver',
              onTap: _makeReservation,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustCard() {
    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Confiance et disponibilite',
              style: AppTextStyles.cardTitle),
          const SizedBox(height: AppSpacing.space8),
          const Text(
            'Consultez le menu du jour, sauvegardez l\'adresse puis passez a une reservation rassurante.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            children: [
              _TrustTile(
                icon: Icons.verified_rounded,
                title: 'Statut',
                value:
                    widget.restaurant['isOpen'] == false ? 'Ferme' : 'Ouvert',
                color: widget.restaurant['isOpen'] == false
                    ? AppColors.brandDanger
                    : AppColors.brandLeaf,
              ),
              const SizedBox(width: 12),
              const _TrustTile(
                icon: Icons.qr_code_2_rounded,
                title: 'QR premium',
                value: 'Menu + CTA',
                color: AppColors.brandGold,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAssociatedDishes() {
    final restaurantId = widget.restaurant['id'].toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Plats associes', style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.space8),
        const Text(
          'Une passerelle directe entre l\'adresse et les recettes qui donnent envie de reserver.',
          style: AppTextStyles.body,
        ),
        const SizedBox(height: AppSpacing.space12),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('dishes')
              .where('restaurantId', isEqualTo: restaurantId)
              .where('available', isEqualTo: true)
              .limit(4)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const DumuniSkeletonList(itemCount: 2);
            }

            final docs = snapshot.data?.docs ?? const [];
            if (docs.isEmpty) {
              return DumuniCard(
                padding: const EdgeInsets.all(AppSpacing.space16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Les plats associes arriveront ici des qu\'ils seront publies.',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    DumuniSecondaryButton(
                      label: 'Voir le menu du jour',
                      icon: Icons.qr_code_2_rounded,
                      onPressed: _openMenu,
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: docs.map((doc) {
                final dish = Map<String, dynamic>.from(
                  doc.data() as Map<String, dynamic>,
                )..['id'] = doc.id;

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space12),
                  child: DumuniCard(
                    onTap: () {
                      _hapticTap();
                      _openPremium(RecipeDetailScreen(recipe: dish));
                    },
                    child: Semantics(
                      button: true,
                      label:
                          'Ouvrir le plat ${(dish['name'] ?? 'Plat du jour').toString()}',
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(AppRadius.radius16),
                            ),
                            child: SizedBox(
                              width: 96,
                              height: 96,
                              child: (dish['image'] ?? '')
                                      .toString()
                                      .startsWith('http')
                                  ? _ParallaxImage(
                                      imageUrl: dish['image'].toString(),
                                      scrollOffset: _scrollOffset,
                                      depth: 6 + (doc.id.length % 3),
                                      fallback: _dishFallback(),
                                    )
                                  : _dishFallback(),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.space16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (dish['name'] ?? 'Plat du jour').toString(),
                                    style: AppTextStyles.cardTitle,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    (dish['description'] ??
                                            'Une specialite a lire puis a gouter sur place.')
                                        .toString(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${dish['price'] ?? 0} FCFA',
                                    style: AppTextStyles.price,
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
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _dishFallback() {
    return Container(
      color: AppColors.brandPrimarySoft,
      child: const Center(
        child:
            Icon(Icons.restaurant_rounded, color: AppColors.brandPrimaryDark),
      ),
    );
  }

  Widget _buildLocationAndServices() {
    final features = List<dynamic>.from(
      widget.restaurant['features'] ?? const ['Wifi', 'Parking', 'Terrasse'],
    );

    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Infos pratiques', style: AppTextStyles.cardTitle),
          const SizedBox(height: AppSpacing.space16),
          _DetailRow(
            icon: Icons.location_on_rounded,
            title: 'Adresse',
            value:
                (widget.restaurant['address'] ?? 'Non renseignee').toString(),
          ),
          const SizedBox(height: AppSpacing.space12),
          _DetailRow(
            icon: Icons.phone_rounded,
            title: 'Telephone',
            value: (widget.restaurant['phone'] ?? 'Non renseigne').toString(),
          ),
          const SizedBox(height: AppSpacing.space12),
          _DetailRow(
            icon: Icons.access_time_rounded,
            title: 'Disponibilite',
            value: widget.restaurant['isOpen'] == false
                ? 'Service momentanement indisponible'
                : 'Pret a accueillir vos prochaines reservations',
          ),
          const SizedBox(height: AppSpacing.space16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: features
                .map(
                  (feature) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandCanvas,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: AppColors.brandLine),
                    ),
                    child: Text(
                      feature.toString(),
                      style: const TextStyle(
                        color: AppColors.brandInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceCard() {
    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Prochaine etape', style: AppTextStyles.cardTitle),
          const SizedBox(height: AppSpacing.space8),
          const Text(
            'Consultez le menu du jour, reservez votre prochaine visite puis gardez l\'adresse dans votre collection.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            children: [
              Expanded(
                child: DumuniSecondaryButton(
                  label: 'Sauvegarder',
                  icon: Icons.favorite_border_rounded,
                  onPressed:
                      _currentUserRole == 'restaurant' ? null : _toggleFavorite,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DumuniPrimaryButton(
                  label: 'Réserver',
                  icon: Icons.restaurant_menu_rounded,
                  onPressed: _makeReservation,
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
                label: 'Menu du jour',
                icon: Icons.qr_code_2_rounded,
                onPressed: _openMenu,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DumuniPrimaryButton(
                label: 'Réserver un plat',
                icon: Icons.restaurant_menu_rounded,
                onPressed: _makeReservation,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleFavorite() async {
    final restaurantId = widget.restaurant['id'].toString();
    final restaurantName = (widget.restaurant['name'] ??
            widget.restaurant['business_name'] ??
            'Restaurant')
        .toString();

    try {
      await _hapticTap();
      await _favoritesService.toggleRestaurantFavorite(
        restaurantId,
        restaurantName,
      );
      if (!mounted) return;
      setState(() => _isFavorite = !_isFavorite);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite
                ? 'Restaurant ajoute a votre collection'
                : 'Restaurant retire de votre collection',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _callRestaurant() {
    _hapticTap();
    final phone = (widget.restaurant['phone'] ?? 'Non renseigne').toString();
    Clipboard.setData(ClipboardData(text: phone));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Numero copie: $phone')),
    );
  }

  void _copyRestaurantName() {
    _hapticTap();
    final name = (widget.restaurant['name'] ??
            widget.restaurant['business_name'] ??
            'Restaurant')
        .toString();
    Clipboard.setData(ClipboardData(text: name));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Nom copie: $name')),
    );
  }

  void _makeReservation() {
    _hapticAction();
    _openPremium(ReservationScreen(restaurant: widget.restaurant));
  }

  void _openMenu() {
    _hapticTap();
    _openPremium(
      MenuQRScannerScreen(
        restaurantId: widget.restaurant['id'].toString(),
        restaurantName: (widget.restaurant['name'] ??
                widget.restaurant['business_name'] ??
                'Restaurant')
            .toString(),
      ),
    );
  }

  Future<void> _startChat() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez vous connecter pour envoyer un message'),
        ),
      );
      return;
    }

    if (_currentUserRole == 'restaurant') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Un restaurateur ne peut pas contacter un autre restaurant ici.',
          ),
        ),
      );
      return;
    }

    final otherUserId = widget.restaurant['id'].toString();
    final otherUserName = (widget.restaurant['name'] ??
            widget.restaurant['business_name'] ??
            'Restaurant')
        .toString();

    try {
      final conversation = await ChatService().getOrCreateDirectConversation(
        otherUserId: otherUserId,
        otherUserName: otherUserName,
        restaurantId: otherUserId,
      );

      if (!mounted) return;
      await _hapticTap();
      _openPremium(ChatRoomScreen(conversation: conversation));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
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

class _HeroPill extends StatelessWidget {
  final String label;
  final Color color;

  const _HeroPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoBadge({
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

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            decoration: BoxDecoration(
              color: AppColors.brandCanvas,
              borderRadius: BorderRadius.circular(AppRadius.radius12),
            ),
            child: Column(
              children: [
                Icon(icon, color: AppColors.brandPrimaryDark, size: 22),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.brandInk,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _TrustTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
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
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(title, style: AppTextStyles.meta),
            const SizedBox(height: 4),
            Text(value, style: AppTextStyles.cardTitle),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.brandPrimarySoft,
            borderRadius: BorderRadius.circular(AppRadius.radius12),
          ),
          child: Icon(icon, color: AppColors.brandPrimaryDark, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.meta),
              const SizedBox(height: 2),
              Text(value, style: AppTextStyles.body),
            ],
          ),
        ),
      ],
    );
  }
}
