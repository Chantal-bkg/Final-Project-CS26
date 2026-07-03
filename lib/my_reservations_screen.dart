import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_access.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'reservation_service.dart';

class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  final ReservationService _reservationService = ReservationService();
  String _selectedFilter = 'Toutes';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.brandCanvas,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: AppBar(title: const Text('Mes Reservations')),
        ),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: AuthRequiredView(
            title: 'Reservations reservees aux membres',
            message:
                'Connectez-vous pour suivre vos tables a venir, vos confirmations et votre historique.',
            icon: Icons.event_busy,
          ),
        ),
      );
    }

    return DumuniScaffold(
      title: 'Mes Reservations',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: DumuniFilterChips(
              options: const ['Toutes', 'A venir', 'Passees'],
              selected: _selectedFilter,
              onSelected: (value) => setState(() => _selectedFilter = value),
            ),
          ),
          Expanded(child: _buildReservationsList()),
        ],
      ),
    );
  }

  Widget _buildReservationsList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _reservationService.getUserReservations(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const DumuniSkeletonList(itemCount: 3);
        }

        final reservations = _applyFilter(snapshot.data ?? const []);
        if (reservations.isEmpty) {
          return const DumuniEmptyState(
            icon: Icons.event_available_rounded,
            title: 'Aucune reservation',
            message:
                'Vos prochaines tables, confirmations et historiques apparaitront ici.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: reservations.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) =>
              _buildReservationCard(reservations[index]),
        );
      },
    );
  }

  List<Map<String, dynamic>> _applyFilter(List<Map<String, dynamic>> source) {
    final now = DateTime.now();
    switch (_selectedFilter) {
      case 'A venir':
        return source.where((r) {
          final date = (r['date'] as Timestamp).toDate();
          return date.isAfter(now);
        }).toList();
      case 'Passees':
        return source.where((r) {
          final date = (r['date'] as Timestamp).toDate();
          return date.isBefore(now);
        }).toList();
      default:
        return source;
    }
  }

  Widget _buildReservationCard(Map<String, dynamic> reservation) {
    final date = (reservation['date'] as Timestamp).toDate();
    final status = (reservation['status'] ?? 'pending').toString();
    final statusMeta = _statusMeta(status, date);
    final canCancel = status == 'pending';
    final requests = (reservation['specialRequests'] ?? '').toString().trim();

    return Dismissible(
      key: Key(reservation['documentId'].toString()),
      direction: canCancel ? DismissDirection.endToStart : DismissDirection.none,
      confirmDismiss: (_) => _confirmCancel(reservation['documentId'].toString()),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 236, 157, 10),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: DumuniCard(
        padding: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(gradient: statusMeta.gradient),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      (reservation['restaurantName'] ?? 'Restaurant').toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      statusMeta.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _metaRow(
                    Icons.calendar_today_rounded,
                    DateFormat('EEEE dd MMM yyyy', 'fr_FR').format(date),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _metaRow(
                    Icons.access_time_rounded,
                    (reservation['time'] ?? '--:--').toString(),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _metaRow(
                    Icons.group_rounded,
                    '${reservation['guests'] ?? 0} personnes',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _metaRow(
                    Icons.qr_code_rounded,
                    (reservation['qrCode'] ?? '').toString(),
                  ),
                  if (requests.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.brandPrimarySoft,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Text(requests, style: AppTextStyles.bodySmall),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color.fromARGB(255, 245, 151, 9)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(value, style: AppTextStyles.bodySmall)),
      ],
    );
  }

  Future<bool> _confirmCancel(String reservationId) async {
    final result = await _reservationService.cancelReservation(reservationId);
    if (!mounted) {
      return false;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'].toString()),
        backgroundColor: result['success'] == true
            ? const Color.fromARGB(255, 226, 146, 7)
            : const Color.fromARGB(255, 235, 155, 35),
      ),
    );
    return result['success'] == true;
  }

  _ReservationStatusMeta _statusMeta(String status, DateTime date) {
    if (date.isBefore(DateTime.now()) && status == 'pending') {
      return const _ReservationStatusMeta(
        label: 'Expiree',
        gradient: AppGradients.surface,
      );
    }
    switch (status) {
      case 'confirmed':
        return const _ReservationStatusMeta(
          label: 'Confirmee',
          gradient: AppGradients.leafAccent,
        );
      case 'cancelled':
        return const _ReservationStatusMeta(
          label: 'Annulee',
          gradient: AppGradients.dangerAccent,
        );
      default:
        return const _ReservationStatusMeta(
          label: 'En attente',
          gradient: AppGradients.cta,
        );
    }
  }
}

class _ReservationStatusMeta {
  final String label;
  final LinearGradient gradient;

  const _ReservationStatusMeta({
    required this.label,
    required this.gradient,
  });
}
