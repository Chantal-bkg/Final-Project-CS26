import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_access.dart';
import 'app_theme.dart';
import 'community_screen.dart';
import 'favorites_screen.dart';
import 'home.dart';
import 'learning_screen.dart';
import 'profile_screen.dart';
import 'recipes_screen.dart';
import 'restaurants_screen.dart';

class AppShell extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AppShell({super.key, this.userData});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  late final List<Widget> _pages = [
    HomeScreen(userData: widget.userData),
    const _ExplorerScreen(),
    RestaurantsScreen(
      onBackPressed: () => setState(() => _currentIndex = 0),
    ),
    const FavoritesScreen(),
    const ProfileScreen(),
  ];

  void _onTabTapped(int index) {
    if (index == 4 && FirebaseAuth.instance.currentUser == null) {
      AppAccess.showSignInRequired(
        context,
        message: 'Connectez-vous pour accéder à votre profil.',
      );
      return;
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.brandSurface,
          border: const Border(top: BorderSide(color: AppColors.brandLine)),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandInk.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: 'Accueil',
                tooltip: 'Accueil',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.explore_rounded),
                label: 'Explorer',
                tooltip: 'Explorer',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.restaurant_menu_rounded),
                label: 'Restaurants',
                tooltip: 'Restaurants',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_rounded),
                label: 'Favoris',
                tooltip: 'Favoris',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_rounded),
                label: 'Profil',
                tooltip: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExplorerScreen extends StatelessWidget {
  const _ExplorerScreen();

  @override
  Widget build(BuildContext context) {
    final cards = [
      _ExplorerItem(
        title: 'Recettes',
        subtitle: 'Comprendre les plats et les refaire chez vous.',
        icon: Icons.restaurant_rounded,
        color: AppColors.brandPrimary,
        builder: (_) => const RecipesScreen(),
      ),
      _ExplorerItem(
        title: 'Cours',
        subtitle: 'Apprendre les gestes et techniques locales.',
        icon: Icons.school_rounded,
        color: AppColors.brandInfo,
        builder: (_) => const LearningScreen(),
      ),
      _ExplorerItem(
        title: 'Communauté',
        subtitle: 'Voir les expériences liées aux plats et restaurants.',
        icon: Icons.people_alt_rounded,
        color: AppColors.brandLeaf,
        builder: (_) => const CommunityScreen(),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      appBar: AppBar(title: const Text('Explorer')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Un plat peut devenir une recette, une adresse, puis une réservation.',
            style: TextStyle(
              color: AppColors.brandInk,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.12,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Parcourez DumuniFaso comme un parcours culinaire unifié.',
            style: TextStyle(
                color: AppColors.brandMuted, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 22),
          for (final card in cards) ...[
            _ExplorerCard(item: card),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _ExplorerCard extends StatelessWidget {
  final _ExplorerItem item;

  const _ExplorerCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: item.builder)),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.brandSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.brandLine),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, color: item.color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      color: AppColors.brandInk,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: const TextStyle(
                      color: AppColors.brandMuted,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.brandMuted),
          ],
        ),
      ),
    );
  }
}

class _ExplorerItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final WidgetBuilder builder;

  const _ExplorerItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.builder,
  });
}
