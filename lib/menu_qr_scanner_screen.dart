import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_theme.dart';
import 'app_widgets.dart';
import 'daily_menu_repository.dart';
import 'favorites_service.dart';
import 'reservation_screen.dart';

class MenuQRScannerScreen extends StatefulWidget {
  final String restaurantId;
  final String restaurantName;

  const MenuQRScannerScreen({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  State<MenuQRScannerScreen> createState() => _MenuQRScannerScreenState();
}

class _MenuQRScannerScreenState extends State<MenuQRScannerScreen> {
  final DailyMenuRepository _dailyMenuRepository = DailyMenuRepository();
  final FavoritesService _favoritesService = FavoritesService();

  List<Map<String, dynamic>> _dailyMenuItems = [];
  bool _isLoading = true;
  String? _error;
  DateTime _menuDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadTodayMenu();
  }

  Future<void> _loadTodayMenu() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final today = DateTime.now();
      final menu = await _dailyMenuRepository.getMenu(
        restaurantId: widget.restaurantId,
        date: today,
      );

      if (!mounted) return;
      setState(() {
        _dailyMenuItems = menu?.items ?? [];
        _menuDate = menu?.date ?? today;
        _error = menu == null
            ? 'Le menu du jour n\'est pas encore disponible'
            : null;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading menu: $e');
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger le menu pour le moment.';
        _isLoading = false;
      });
    }
  }

  Map<String, List<Map<String, dynamic>>> _groupByCategory(
    List<Map<String, dynamic>> items,
  ) {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final item in items) {
      final category = (item['category'] ?? 'Autre').toString();
      grouped.putIfAbsent(category, () => []).add(item);
    }
    return grouped;
  }

  int _calculateTotalPrice() {
    return _dailyMenuItems.fold<int>(
      0,
      (total, item) => total + _asInt(item['price']),
    );
  }

  int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Menu du jour'),
            Text(
              widget.restaurantName,
              style: const TextStyle(
                color: AppColors.brandMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadTodayMenu,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: _isLoading
          ? const DumuniSkeletonList(itemCount: 3)
          : _error != null
              ? DumuniEmptyState(
                  icon: Icons.restaurant_menu_rounded,
                  title: 'Menu indisponible',
                  message: _error!,
                  actionLabel: 'Réessayer',
                  onAction: _loadTodayMenu,
                )
              : _dailyMenuItems.isEmpty
                  ? const DumuniEmptyState(
                      icon: Icons.no_food_rounded,
                      title: 'Aucun plat aujourd\'hui',
                      message:
                          'Le restaurant publiera son menu ici dès qu’il sera prêt.',
                    )
                  : _buildMenuContent(),
    );
  }

  Widget _buildMenuContent() {
    final groupedItems = _groupByCategory(_dailyMenuItems);

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: _loadTodayMenu,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _buildMenuHeader(),
          const SizedBox(height: AppSpacing.space16),
          _buildActionRow(),
          const SizedBox(height: AppSpacing.space24),
          for (final entry in groupedItems.entries) ...[
            _CategoryTitle(title: entry.key),
            const SizedBox(height: AppSpacing.space12),
            for (final item in entry.value) _MenuItemCard(item: item),
            const SizedBox(height: AppSpacing.space20),
          ],
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildMenuHeader() {
    final popularItems = _dailyMenuItems.take(2).map((item) {
      return (item['name'] ?? 'Plat').toString();
    }).join(' • ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: BoxDecoration(
        gradient: AppGradients.cta,
        borderRadius: BorderRadius.circular(AppRadius.radius16),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppRadius.radius12),
                ),
                child: const Icon(Icons.qr_code_2_rounded, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const Text(
                        'Mis a jour aujourd\'hui',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    Text(
                      DateFormat('EEEE dd MMMM yyyy', 'fr_FR')
                          .format(_menuDate),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Text(
                      '${_dailyMenuItems.length} plat(s) disponibles',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (popularItems.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.space8),
                      Text(
                        'Populaires: $popularItems',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.radius12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
            child: Row(
              children: [
                const Icon(Icons.payments_rounded,
                    color: Colors.white, size: 18),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: Text(
                    'Menu complet: ${_calculateTotalPrice()} FCFA',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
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

  Widget _buildActionRow() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: DumuniPrimaryButton(
                label: 'Reserver une prochaine fois',
                icon: Icons.calendar_month_rounded,
                onPressed: _openReservation,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space12),
        Row(
          children: [
            Expanded(
              child: DumuniSecondaryButton(
                label: 'Sauvegarder',
                icon: Icons.favorite_border_rounded,
                onPressed: _saveRestaurant,
              ),
            ),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: DumuniSecondaryButton(
                label: 'Partager',
                icon: Icons.ios_share_rounded,
                onPressed: _shareMenu,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space12),
        DumuniCard(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.brandLeafSoft,
                  borderRadius: BorderRadius.circular(AppRadius.radius12),
                ),
                child: const Icon(
                  Icons.flash_on_rounded,
                  color: AppColors.brandLeaf,
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              const Expanded(
                child: Text(
                  'Consultation rapide sans compte: l\'experience QR reste instantanee, puis vous pouvez reserver ou sauvegarder quand vous etes pret.',
                  style: AppTextStyles.body,
                ),
              ),
              IconButton(
                tooltip: 'Donner un avis',
                onPressed: _leaveFeedback,
                icon: const Icon(
                  Icons.rate_review_rounded,
                  color: AppColors.brandPrimaryDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return DumuniCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.brandLeafSoft,
              borderRadius: BorderRadius.circular(AppRadius.radius12),
            ),
            child: const Icon(Icons.local_dining_rounded,
                color: AppColors.brandLeaf),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bon appetit!',
                  style: TextStyle(
                    color: AppColors.brandInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  'Merci de votre visite chez ${widget.restaurantName}.',
                  style: const TextStyle(
                    color: AppColors.brandMuted,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveRestaurant() async {
    try {
      await _favoritesService.toggleRestaurantFavorite(
        widget.restaurantId,
        widget.restaurantName,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restaurant ajoute ou mis a jour dans votre collection'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Connectez-vous pour sauvegarder ce restaurant'),
        ),
      );
    }
  }

  void _shareMenu() {
    final text =
        'Menu du jour chez ${widget.restaurantName} - ${DateFormat('dd/MM/yyyy').format(_menuDate)}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Texte pret a partager: $text')),
    );
  }

  void _leaveFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('L\'avis client sera disponible dans la prochaine etape.'),
      ),
    );
  }

  void _openReservation() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReservationScreen(
          restaurant: {
            'id': widget.restaurantId,
            'name': widget.restaurantName,
            'city': 'Burkina Faso',
            'specialty': 'Cuisine locale',
          },
        ),
      ),
    );
  }
}

class _CategoryTitle extends StatelessWidget {
  final String title;

  const _CategoryTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: AppColors.brandPrimary,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        ),
        const SizedBox(width: AppSpacing.space12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.brandInk,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const _MenuItemCard({required this.item});

  int _price() {
    final value = item['price'];
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final name = (item['name'] ?? 'Sans nom').toString();
    final category = (item['category'] ?? 'Plat').toString();
    final description = (item['description'] ?? '').toString();
    final available = item['available'] != false;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space12),
      child: DumuniCard(
        padding: const EdgeInsets.all(AppSpacing.space16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: available
                    ? AppColors.brandPrimarySoft
                    : AppColors.brandLine,
                borderRadius: BorderRadius.circular(AppRadius.radius12),
              ),
              child: Center(
                child: Text(
                  category.isEmpty ? 'P' : category[0].toUpperCase(),
                  style: TextStyle(
                    color: available
                        ? AppColors.brandPrimaryDark
                        : AppColors.brandMuted,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.brandInk,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                          ),
                        ),
                      ),
                      if (!available) const SizedBox(width: AppSpacing.space8),
                      if (!available)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.brandLine,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: const Text(
                            'Epuisé',
                            style: TextStyle(
                              color: AppColors.brandMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.space4),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.brandMuted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.space8),
                  Text(
                    '${_price()} FCFA',
                    style: const TextStyle(
                      color: AppColors.brandGold,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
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
}
