import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';
import 'app_widgets.dart';
import 'chat_list_screen.dart';
import 'community_screen.dart';
import 'favorites_screen.dart';
import 'learning_screen.dart';
import 'main.dart';
import 'my_reservations_screen.dart';
import 'notification_service.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'recipe_detail_screen.dart';
import 'recipes_screen.dart';
import 'restaurant_detail_screen.dart';
import 'restaurant_owner_dashboard.dart';
import 'restaurant_owner_registration.dart';
import 'restaurants_screen.dart';
import 'trainer_dashboard.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const HomeScreen({super.key, this.userData});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  User? _currentUser;
  Map<String, dynamic>? _userData;
  late final AnimationController _animationController;
  late final Animation<double> _fadeIn;
  late final AnimationController _skeletonPulseController;
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeIn = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _skeletonPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _scrollController.addListener(_onScroll);
    _loadUserData();
    _animationController.forward();
  }

  void _onScroll() {
    final nextOffset = _scrollController.offset;
    if ((nextOffset - _scrollOffset).abs() > 4) {
      setState(() => _scrollOffset = nextOffset);
    }
  }

  Future<void> _loadUserData() async {
    if (widget.userData != null) {
      setState(() {
        _userData = widget.userData;
        _currentUser = FirebaseAuth.instance.currentUser;
      });
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _currentUser = user);
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists && mounted) {
        setState(() => _userData = doc.data());
      }
    } catch (_) {}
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
        transitionDuration: const Duration(milliseconds: 340),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          final curve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          final slide = Tween<Offset>(
            begin: const Offset(0.05, 0),
            end: Offset.zero,
          ).animate(curve);
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    _skeletonPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      drawer: _buildDrawer(context),
      body: FadeTransition(
        opacity: _fadeIn,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildHeroAppBar(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStaggeredSection(0, _buildQuickActions()),
                    const SizedBox(height: 18),
                    _buildStaggeredSection(1, _buildExperienceStrip()),
                    const SizedBox(height: 24),
                    const SizedBox(height: 24),
                    _buildStaggeredSection(
                      2,
                      _buildSectionHeader(
                        title: 'Menu du jour',
                        subtitle:
                            'Prets a reserver: plats disponibles chez nos partenaires.',
                        actionLabel: 'Recettes',
                        onAction: () async {
                          await _hapticTap();
                          _openPremium(const RecipesScreen());
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStaggeredSection(3, _buildTodayMenus()),
                    const SizedBox(height: 24),
                    _buildStaggeredSection(
                      4,
                      _buildSectionHeader(
                        title: 'Recettes populaires',
                        subtitle:
                            'Cuisine locale, prix visibles, lecture rapide mobile.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStaggeredSection(5, _buildPopularRecipesGrid()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaggeredSection(int index, Widget child) {
    final start = (0.08 * index).clamp(0.0, 0.78);
    final end = (start + 0.22).clamp(0.22, 1.0);
    final animation = CurvedAnimation(
      parent: _animationController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }

  SliverAppBar _buildHeroAppBar() {
    final userName = (_userData?['name'] ?? '').toString().trim();
    final greetingName =
        userName.isEmpty ? 'Gourmand' : userName.split(' ').first;

    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.brandPrimaryDark,
      leading: Builder(
        builder: (context) => Semantics(
          button: true,
          label: 'Ouvrir le menu principal',
          child: IconButton(
            tooltip: 'Menu principal',
            icon: const Icon(Icons.menu_rounded, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      title: const Text(
        'DumuniFaso',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 20,
        ),
      ),
      actions: [
        Semantics(
          button: true,
          label: 'Ouvrir la communaute',
          child: IconButton(
            tooltip: 'Communaute',
            icon: const Icon(Icons.people_alt_rounded, color: Colors.white),
            onPressed: () async {
              await _hapticTap();
              _openPremium(const CommunityScreen());
            },
          ),
        ),
        StreamBuilder<int>(
          stream: NotificationService().getUnreadCount(),
          builder: (context, snapshot) {
            final unread = snapshot.data ?? 0;
            return Stack(
              children: [
                Semantics(
                  button: true,
                  label: unread > 0
                      ? 'Ouvrir les notifications, $unread non lues'
                      : 'Ouvrir les notifications',
                  child: IconButton(
                    tooltip: 'Notifications',
                    icon: const Icon(Icons.notifications_none_rounded,
                        color: Colors.white),
                    onPressed: () async {
                      await _hapticTap();
                      _openPremium(const NotificationsScreen());
                    },
                  ),
                ),
                if (unread > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandGold,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        unread > 9 ? '9+' : '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(width: 4),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/image2.jpg', fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.brandInk.withValues(alpha: 0.62),
                    AppColors.brandInk.withValues(alpha: 0.22),
                    AppColors.brandPrimary.withValues(alpha: 0.35),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 60, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandLeaf.withValues(alpha: 0.86),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const Text(
                        'Cuisine locale premium',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Bonjour $greetingName,\ntrouvez votre prochain coup de coeur.',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 29,
                        fontWeight: FontWeight.w900,
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Decouvrir -> Comprendre -> Reserver en quelques gestes.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: DumuniPrimaryButton(
            label: 'Explorer recettes',
            icon: Icons.menu_book_rounded,
            onPressed: () async {
              await _hapticAction();
              _openPremium(const RecipesScreen());
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: DumuniSecondaryButton(
            label: 'Voir restaurants',
            icon: Icons.restaurant_menu_rounded,
            onPressed: () async {
              await _hapticTap();
              _openPremium(const RestaurantsScreen());
            },
          ),
        ),
      ],
    );
  }

  Widget _buildExperienceStrip() {
    return DumuniCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.brandPrimarySoft,
              borderRadius: BorderRadius.circular(AppRadius.radius12),
            ),
            child: const Icon(
              Icons.qr_code_scanner_rounded,
              color: AppColors.brandPrimaryDark,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Scannez un QR menu en restaurant pour consulter rapidement les plats du jour.',
              style: TextStyle(
                color: AppColors.brandInk,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              await _hapticTap();
              _openPremium(const RestaurantsScreen());
            },
            child: const Text('Commencer'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.sectionTitle),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.brandMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }

  Widget _buildRestaurantsCarousel() {
    return SizedBox(
      height: 238,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('profiles')
            .where('role', isEqualTo: 'restaurant')
            .limit(10)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildHorizontalCardSkeleton();
          }

          final docs = snapshot.data?.docs ?? const [];
          if (docs.isEmpty) {
            return const DumuniCard(
              padding: EdgeInsets.all(18),
              child: Center(
                child: Text(
                  'Aucun restaurant disponible pour le moment.',
                  style: TextStyle(color: AppColors.brandMuted),
                ),
              ),
            );
          }

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = Map<String, dynamic>.from(
                doc.data() as Map<String, dynamic>,
              );
              final name = (data['business_name'] ?? 'Restaurant').toString();
              final city = (data['city'] ?? 'Burkina Faso').toString();
              final specialty =
                  (data['specialty'] ?? 'Cuisine locale').toString();
              final image = (data['image'] ?? '').toString();

              return _RevealItem(
                delayMs: 70 * (index + 1),
                child: SizedBox(
                  width: 250,
                  child: Semantics(
                    button: true,
                    label: 'Ouvrir le restaurant $name',
                    child: DumuniCard(
                      onTap: () {
                        data['id'] = doc.id;
                        data['name'] = name;
                        _hapticTap();
                        _openPremium(RestaurantDetailScreen(restaurant: data));
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(AppRadius.radius16),
                              ),
                              child: _ParallaxImage(
                                imageUrl: image,
                                fallback: _imageFallback(),
                                scrollOffset: _scrollOffset,
                                depth: 8 + (index % 3) * 2,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.cardTitle,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '$specialty - $city',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.meta,
                                ),
                                const SizedBox(height: 10),
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 18,
                                      color: AppColors.brandPrimaryDark,
                                    ),
                                    SizedBox(width: 2),
                                    Text(
                                      'Voir le menu',
                                      style: TextStyle(
                                        color: AppColors.brandPrimaryDark,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTodayMenus() {
    return SizedBox(
      height: 236,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('dishes')
            .where('available', isEqualTo: true)
            .limit(10)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildHorizontalCardSkeleton();
          }

          final docs = snapshot.data?.docs ?? const [];
          if (docs.isEmpty) {
            return const DumuniCard(
              padding: EdgeInsets.all(18),
              child: Center(
                child: Text(
                  'Pas encore de plat disponible aujourd\'hui.',
                  style: TextStyle(color: AppColors.brandMuted),
                ),
              ),
            );
          }

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final title = (data['name'] ?? 'Plat').toString();
              final image = (data['image'] ?? '').toString();
              final price = (data['price'] ?? '').toString();
              final restaurantName =
                  (data['restaurantName'] ?? 'Restaurant local').toString();

              return _RevealItem(
                delayMs: 70 * (index + 1),
                child: SizedBox(
                  width: 250,
                  child: Semantics(
                    button: true,
                    label: 'Ouvrir le plat $title',
                    child: DumuniCard(
                      onTap: () {
                        _hapticTap();
                        _openPremium(const RecipesScreen());
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(AppRadius.radius16),
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  _ParallaxImage(
                                    imageUrl: image,
                                    fallback: _imageFallback(),
                                    scrollOffset: _scrollOffset,
                                    depth: 7 + (index % 3) * 2,
                                  ),
                                  Align(
                                    alignment: Alignment.topLeft,
                                    child: Container(
                                      margin: const EdgeInsets.all(10),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.brandLeaf,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                      child: const Text(
                                        'Disponible',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.cardTitle,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  restaurantName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.meta,
                                ),
                                const SizedBox(height: 8),
                                Text('$price FCFA', style: AppTextStyles.price),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPopularRecipesGrid() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('dishes')
          .where('available', isEqualTo: true)
          .limit(4)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildRecipesGridSkeleton();
        }

        final docs = snapshot.data?.docs ?? const [];
        if (docs.isEmpty) {
          return const DumuniCard(
            padding: EdgeInsets.all(18),
            child: Center(
              child: Text(
                'Aucune recette populaire disponible.',
                style: TextStyle(color: AppColors.brandMuted),
              ),
            ),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          itemCount: docs.length,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final image = (data['image'] ?? '').toString();
            final title = (data['name'] ?? 'Plat').toString();
            final price = (data['price'] ?? '').toString();

            return _RevealItem(
              delayMs: 90 * (index + 1),
              child: Semantics(
                button: true,
                label: 'Ouvrir la recette $title',
                child: DumuniCard(
                  onTap: () {
                    _hapticTap();
                    _openPremium(RecipeDetailScreen(recipe: data));
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadius.radius16),
                          ),
                          child: _ParallaxImage(
                            imageUrl: image,
                            fallback: _imageFallback(),
                            scrollOffset: _scrollOffset,
                            depth: 6 + (index % 2) * 2,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.brandInk,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('$price FCFA', style: AppTextStyles.price),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _imageFallback() {
    return Container(
      color: AppColors.brandPrimarySoft,
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_menu_rounded,
        color: AppColors.brandPrimary,
        size: 36,
      ),
    );
  }

  Widget _buildHorizontalCardSkeleton() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (_, __) => SizedBox(
        width: 250,
        child: DumuniCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _PulseSkeletonBox(height: 120),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _PulseSkeletonBox(height: 14, width: 130),
                    SizedBox(height: 8),
                    _PulseSkeletonBox(height: 12, width: 180),
                    SizedBox(height: 10),
                    _PulseSkeletonBox(height: 12, width: 70),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipesGridSkeleton() {
    return GridView.builder(
      shrinkWrap: true,
      itemCount: 4,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (_, __) => DumuniCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Expanded(child: _PulseSkeletonBox(height: double.infinity)),
            Padding(
              padding: EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PulseSkeletonBox(height: 14, width: 110),
                  SizedBox(height: 8),
                  _PulseSkeletonBox(height: 12, width: 70),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final isLoggedIn = _currentUser != null;
    final userRole = (_userData?['role'] ?? '').toString();
    final userName =
        (_userData?['name'] ?? _currentUser?.email ?? 'Invite').toString();
    final userEmail =
        (_userData?['email'] ?? _currentUser?.email ?? '').toString();

    return Drawer(
      child: Container(
        color: AppColors.brandPrimaryDark,
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white,
                      child: Text(
                        userName.isEmpty ? 'D' : userName[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.brandPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          if (isLoggedIn)
                            Text(
                              userEmail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white24),
              if (!isLoggedIn) ...[
                _drawerItem(
                  icon: Icons.login_rounded,
                  label: 'Se connecter',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                ),
                _drawerItem(
                  icon: Icons.person_add_rounded,
                  label: 'S inscrire',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    );
                  },
                ),
              ],
              if (isLoggedIn) ...[
                _drawerItem(
                  icon: Icons.person_rounded,
                  label: 'Mon profil',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                ),
                _drawerItem(
                  icon: Icons.favorite_rounded,
                  label: 'Mes favoris',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const FavoritesScreen()),
                    );
                  },
                ),
                _drawerItem(
                  icon: Icons.event_note_rounded,
                  label: 'Mes reservations',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MyReservationsScreen(),
                      ),
                    );
                  },
                ),
                _drawerItem(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'Mes messages',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ChatListScreen()),
                    );
                  },
                ),
                if (userRole == 'formateur')
                  _drawerItem(
                    icon: Icons.school_rounded,
                    label: 'Espace formateur',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TrainerDashboard(),
                        ),
                      );
                    },
                  ),
                if (userRole == 'restaurant')
                  _drawerItem(
                    icon: Icons.storefront_rounded,
                    label: 'Espace restaurateur',
                    onTap: () async {
                      Navigator.pop(context);
                      final user = FirebaseAuth.instance.currentUser;
                      if (user == null) return;
                      final profileDoc = await FirebaseFirestore.instance
                          .collection('profiles')
                          .doc(user.uid)
                          .get();
                      final needsRegistration = profileDoc.exists
                          ? (profileDoc.data()?['business_name'] ?? '')
                              .toString()
                              .trim()
                              .isEmpty
                          : true;
                      if (needsRegistration) {
                        if (!mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RestaurantOwnerRegistration(),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RestaurantOwnerDashboard(),
                          ),
                        );
                      }
                    },
                  ),
                _drawerItem(
                  icon: Icons.logout_rounded,
                  label: 'Se deconnecter',
                  onTap: () async {
                    Navigator.pop(context);
                    await FirebaseAuth.instance.signOut();
                    if (mounted) {
                      setState(() {
                        _currentUser = null;
                        _userData = null;
                      });
                    }
                  },
                ),
              ],
              const Divider(color: Colors.white24),
              _drawerItem(
                icon: Icons.explore_rounded,
                label: 'Explorer recettes',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RecipesScreen()),
                  );
                },
              ),
              _drawerItem(
                icon: Icons.restaurant_menu_rounded,
                label: 'Restaurants',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const RestaurantsScreen()),
                  );
                },
              ),
              _drawerItem(
                icon: Icons.school_rounded,
                label: 'Apprentissage',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LearningScreen()),
                  );
                },
              ),
              _drawerItem(
                icon: Icons.people_alt_rounded,
                label: 'Communaute',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CommunityScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      dense: true,
      leading: Icon(icon, color: Colors.white),
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PulseSkeletonBox extends StatelessWidget {
  final double height;
  final double? width;

  const _PulseSkeletonBox({
    required this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.35, end: 0.75),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeInOut,
      builder: (context, value, _) {
        return Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: AppColors.brandLine.withValues(alpha: value),
            borderRadius: BorderRadius.circular(AppRadius.radius12),
          ),
        );
      },
      onEnd: () {},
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
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.06),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class _ParallaxImage extends StatelessWidget {
  final String imageUrl;
  final Widget fallback;
  final double scrollOffset;
  final double depth;

  const _ParallaxImage({
    required this.imageUrl,
    required this.fallback,
    required this.scrollOffset,
    this.depth = 8,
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
