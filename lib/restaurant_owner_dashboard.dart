import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'add_dish_screen.dart';
import 'app_shell.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'daily_menu_manager_screen.dart';
import 'premium_widgets.dart';
import 'profile_screen.dart';
import 'qr_code_screen.dart';
import 'reservation_service.dart';
import 'restaurant_owner_registration.dart';

class RestaurantOwnerDashboard extends StatefulWidget {
  const RestaurantOwnerDashboard({super.key});

  @override
  State<RestaurantOwnerDashboard> createState() =>
      _RestaurantOwnerDashboardState();
}

class _RestaurantOwnerDashboardState extends State<RestaurantOwnerDashboard> {
  bool _isLoading = true;
  bool _needsRestaurantRegistration = false;
  final ReservationService _reservationService = ReservationService();

  Map<String, dynamic> restaurantInfo = {
    'name': 'Chargement...',
    'owner': '',
    'phone': '',
    'email': '',
    'address': '',
    'image': '',
    'restaurant_id': '',
  };

  List<Map<String, dynamic>> dishesList = [];

  Map<String, dynamic> stats = {
    'totalDishes': 0,
    'activeDishes': 0,
    'totalOrders': 0,
    'revenue': 0,
  };

  @override
  void initState() {
    super.initState();
    _loadRestaurantData();
  }

  Future<void> _loadRestaurantData() async {
    try {
      _needsRestaurantRegistration = false;
      restaurantInfo = {
        'name': 'Chargement...',
        'owner': '',
        'phone': '',
        'email': '',
        'address': '',
        'image': '',
        'restaurant_id': '',
      };

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (userDoc.exists) {
        final data = userDoc.data()!;
        restaurantInfo['owner'] = data['name'] ?? '';
        restaurantInfo['phone'] = data['phone'] ?? '';
        restaurantInfo['email'] = data['email'] ?? user.email ?? '';
      }

      final profileDoc = await FirebaseFirestore.instance
          .collection('profiles')
          .doc(user.uid)
          .get();
      if (profileDoc.exists) {
        final pData = profileDoc.data()!;
        final businessName = (pData['business_name'] ?? '').toString().trim();
        final hasValidBusinessName =
            businessName.isNotEmpty && businessName.toLowerCase() != 'resto';

        if (!hasValidBusinessName) {
          await _deletePlaceholderRestaurantData(user.uid);
          _needsRestaurantRegistration = true;
          restaurantInfo['restaurant_id'] = '';
        } else {
          restaurantInfo['name'] = businessName;
          restaurantInfo['address'] = pData['location'] ?? '';
          restaurantInfo['restaurant_id'] = user.uid;
          restaurantInfo['image'] = pData['image'] ?? '';
        }
      } else {
        _needsRestaurantRegistration = true;
      }

      final dishesSnapshot = await FirebaseFirestore.instance
          .collection('dishes')
          .where('restaurantId', isEqualTo: user.uid)
          .get();

      dishesList = dishesSnapshot.docs.map((doc) {
        final d = doc.data();
        return {
          'id': doc.id,
          'name': d['name'] ?? '',
          'price': d['price'] ?? 0,
          'category': d['category'] ?? '',
          'image': d['image'] ??
              'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400',
          'available': d['available'] ?? true,
        };
      }).toList();

      stats['totalDishes'] = dishesList.length;
      stats['activeDishes'] =
          dishesList.where((dish) => dish['available'] == true).length;

      final reservationStats =
          await _reservationService.getReservationStats(user.uid);
      if (reservationStats['success'] == true) {
        stats['totalOrders'] = reservationStats['total'] ?? 0;
        stats['revenue'] = reservationStats['confirmed'] ?? 0;
      }
    } catch (e) {
      debugPrint('Erreur Firebase: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deletePlaceholderRestaurantData(String userId) async {
    final firestore = FirebaseFirestore.instance;

    final dishesSnapshot = await firestore
        .collection('dishes')
        .where('restaurantId', isEqualTo: userId)
        .get();
    for (final doc in dishesSnapshot.docs) {
      await doc.reference.delete();
    }

    await firestore.collection('profiles').doc(userId).delete();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.brandPrimary),
        ),
      );
    }

    if (_needsRestaurantRegistration) {
      return DumuniScaffold(
        title: 'Compléter mon restaurant',
        actions: [
          IconButton(
            tooltip: 'Accueil',
            icon: const Icon(Icons.home_rounded),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AppShell()),
            ),
          ),
          IconButton(
            tooltip: 'Deconnexion',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              final navigator = Navigator.of(context);
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              navigator.pushReplacement(
                MaterialPageRoute(builder: (_) => const AppShell()),
              );
            },
          ),
        ],
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.storefront_rounded,
                    size: 96, color: AppColors.brandPrimary),
                const SizedBox(height: 24),
                const Text(
                  'Il semble que votre restaurant ne soit pas encore complété.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Veuillez ajouter les informations de votre restaurant pour accéder à votre espace restaurateur.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.brandMuted,
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RestaurantOwnerRegistration(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 28,
                    ),
                  ),
                  child: const Text('Ajouter mon restaurant'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return DumuniScaffold(
      title: 'Espace Restaurateur',
      actions: [
        IconButton(
          tooltip: 'Accueil',
          icon: const Icon(Icons.home_rounded),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AppShell()),
          ),
        ),
        IconButton(
          tooltip: 'Deconnexion',
          icon: const Icon(Icons.logout_rounded),
          onPressed: () async {
            final navigator = Navigator.of(context);
            await FirebaseAuth.instance.signOut();
            if (!mounted) {
              return;
            }
            navigator.pushReplacement(
              MaterialPageRoute(builder: (_) => const AppShell()),
            );
          },
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddDishScreen()),
          );
          if (result == true) {
            _loadRestaurantData();
          }
        },
        backgroundColor: AppColors.brandPrimary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Nouveau plat',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadRestaurantData,
        color: AppColors.brandPrimary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
          children: [
            _buildHero(),
            const SizedBox(height: AppSpacing.xl),
            _buildStatsCards(),
            const SizedBox(height: AppSpacing.xl),
            _buildQuickActions(),
            const SizedBox(height: AppSpacing.xl),
            _buildDishesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: AppGradients.cta,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.floating,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            child: const Icon(
              Icons.storefront_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurantInfo['name'].toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  restaurantInfo['address'].toString(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'Gestion premium • ${restaurantInfo['owner']}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            'Plats',
            '${stats['totalDishes']}',
            Icons.menu_book_rounded,
            AppColors.brandInfo,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _statCard(
            'Actifs',
            '${stats['activeDishes']}',
            Icons.check_circle_rounded,
            AppColors.brandLeaf,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _statCard(
            'Reservations',
            '${stats['totalOrders']}',
            Icons.shopping_bag_rounded,
            AppColors.brandGold,
          ),
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(value, style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: AppTextStyles.metaSmall),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Actions rapides', style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'Des raccourcis clairs pour administrer votre vitrine sans friction.',
          style: AppTextStyles.meta,
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _quickAction(
                icon: Icons.qr_code_rounded,
                label: 'Menu QR',
                subtitle: 'Partager instantanement',
                accent: AppColors.brandGold,
                onTap: () {
                  if (restaurantInfo['restaurant_id'].toString().isEmpty) {
                    _showDataLoadingError();
                    return;
                  }
                  final qrData = Map<String, dynamic>.from(restaurantInfo)
                    ..['id'] = restaurantInfo['restaurant_id'];
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QRCodeScreen(restaurant: qrData),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _quickAction(
                icon: Icons.today_rounded,
                label: 'Menu du jour',
                subtitle: 'Mettre a jour',
                accent: AppColors.brandLeaf,
                onTap: () {
                  if (restaurantInfo['restaurant_id'].toString().isEmpty) {
                    _showDataLoadingError();
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DailyMenuManagerScreen(
                        restaurantId:
                            restaurantInfo['restaurant_id'].toString(),
                        restaurantName: restaurantInfo['name'].toString(),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: _quickAction(
                icon: Icons.delete_outline_rounded,
                label: 'Supprimer',
                subtitle: 'Restaurant',
                accent: Colors.red,
                onTap: _deleteRestaurant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return PremiumCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(label, style: AppTextStyles.subtitle),
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle, style: AppTextStyles.metaSmall),
        ],
      ),
    );
  }

  void _showDataLoadingError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content:
            Text('Veuillez patienter, les donnees du restaurant arrivent.'),
        backgroundColor: AppColors.brandGold,
      ),
    );
  }

  Future<void> _deleteRestaurant() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le restaurant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Êtes-vous sûr de vouloir supprimer "${restaurantInfo['name']}" ?',
            ),
            const SizedBox(height: 12),
            const Text(
              'Cette action supprimera également tous vos plats et ne peut pas être annulée.',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      setState(() => _isLoading = true);
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Supprimer tous les plats du restaurant
      final dishesSnapshot = await FirebaseFirestore.instance
          .collection('dishes')
          .where('restaurantId', isEqualTo: user.uid)
          .get();
      for (final doc in dishesSnapshot.docs) {
        await doc.reference.delete();
      }

      // Supprimer le document de profil du restaurant
      await FirebaseFirestore.instance
          .collection('profiles')
          .doc(user.uid)
          .delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restaurant supprimé avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      // Rediriger vers le dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RestaurantOwnerDashboard()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la suppression: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildDishesSection() {
    if (dishesList.isEmpty) {
      return PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Aucun plat enregistre', style: AppTextStyles.cardTitle),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Ajoutez votre premier plat pour activer votre carte, votre menu et les parcours de reservation.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: PremiumButton(
                label: 'Ajouter un premier plat',
                icon: Icons.add_rounded,
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddDishScreen()),
                  );
                  if (result == true) {
                    _loadRestaurantData();
                  }
                },
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Mes plats', style: AppTextStyles.sectionTitle),
            ),
            Text(
              '${dishesList.length} au total',
              style: AppTextStyles.metaSmall,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ...dishesList.map(_dishCard),
      ],
    );
  }

  Widget _dishCard(Map<String, dynamic> dish) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: PremiumCard(
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Image.network(
                dish['image'].toString(),
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 64,
                  height: 64,
                  color: AppColors.brandPrimarySoft,
                  child: const Icon(
                    Icons.fastfood_rounded,
                    color: AppColors.brandPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish['name'].toString(),
                    style: AppTextStyles.subtitle,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${dish['price']} FCFA',
                    style: AppTextStyles.priceSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    dish['category'].toString(),
                    style: AppTextStyles.metaSmall,
                  ),
                ],
              ),
            ),
            Switch(
              value: dish['available'] == true,
              activeThumbColor: AppColors.brandPrimary,
              onChanged: (value) async {
                setState(() => dish['available'] = value);
                await FirebaseFirestore.instance
                    .collection('dishes')
                    .doc(dish['id'].toString())
                    .update({'available': value});
                _loadRestaurantData();
              },
            ),
          ],
        ),
      ),
    );
  }
}
