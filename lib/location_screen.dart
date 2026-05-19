import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'app_catalog_service.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'restaurant_detail_screen.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final AppCatalogService _catalogService = AppCatalogService();
  String _selectedCity = 'Toutes';

  @override
  Widget build(BuildContext context) {
    return DumuniScaffold(
      title: 'Autour de moi',
      body: Column(
        children: [
          _buildHero(),
          StreamBuilder<List<String>>(
            stream: _catalogService.restaurantCities(),
            builder: (context, snapshot) {
              final cities = AppCatalogService.withAllOption(
                snapshot.data ?? const [],
              );
              if (!cities.contains(_selectedCity)) {
                _selectedCity = 'Toutes';
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: DumuniFilterChips(
                    options: cities,
                    selected: _selectedCity,
                    onSelected: (value) =>
                        setState(() => _selectedCity = value),
                  ),
                ),
              );
            },
          ),
          Expanded(child: _buildNearbyList()),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: AppGradients.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.brandLine),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Explorez les meilleures adresses par zone',
            style: AppTextStyles.pageTitle,
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'Une lecture mobile simple: choisissez une ville, comparez les adresses et ouvrez directement le bon detail.',
            style: AppTextStyles.body,
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyList() {
    Query<Map<String, dynamic>> query =
        FirebaseFirestore.instance.collection('profiles');
    if (_selectedCity != 'Toutes') {
      query = query.where('city', isEqualTo: _selectedCity);
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const DumuniSkeletonList(itemCount: 3);
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const DumuniEmptyState(
            icon: Icons.location_off_rounded,
            title: 'Aucune adresse disponible',
            message:
                'Les restaurants disponibles dans cette zone apparaitront ici des qu ils seront publies.',
          );
        }

        final restaurants = snapshot.data!.docs
            .map((doc) => {
                  ...doc.data(),
                  'id': doc.id,
                  'name': doc.data()['business_name'],
                })
            .toList();

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: restaurants.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) =>
              _buildLocationCard(restaurants[index]),
        );
      },
    );
  }

  Widget _buildLocationCard(Map<String, dynamic> restaurant) {
    final image = (restaurant['image'] ?? '').toString();
    final city = (restaurant['city'] ?? 'Burkina Faso').toString();
    final specialty = (restaurant['specialty'] ?? 'Cuisine locale').toString();
    final address = (restaurant['location'] ?? '').toString();

    return DumuniCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RestaurantDetailScreen(restaurant: restaurant),
        ),
      ),
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 156,
            width: double.infinity,
            child: image.startsWith('http')
                ? Image.network(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imageFallback(),
                  )
                : _imageFallback(),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (restaurant['name'] ?? 'Restaurant').toString(),
                  style: AppTextStyles.cardTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text('$specialty • $city', style: AppTextStyles.meta),
                if (address.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 16,
                        color: AppColors.brandPrimary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          address,
                          style: AppTextStyles.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: AppColors.brandPrimarySoft,
      child: const Center(
        child: Icon(
          Icons.storefront_rounded,
          color: AppColors.brandPrimary,
          size: 38,
        ),
      ),
    );
  }
}
