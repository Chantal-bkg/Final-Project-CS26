import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class ReservationService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // Générer un code QR unique pour la réservation
  String _generateQRCode() {
    final random = Random();
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return String.fromCharCodes(Iterable.generate(
      12,
      (_) => chars.codeUnitAt(random.nextInt(chars.length)),
    ));
  }

  // Créer une nouvelle réservation
  Future<Map<String, dynamic>> createReservation({
    required String restaurantId,
    required String restaurantName,
    required DateTime date,
    required String time,
    required int guests,
    required String contactPhone,
    String? specialRequests,
    List<String>? selectedDishes,
  }) async {
    if (currentUserId == null) {
      throw Exception('Utilisateur non connecté');
    }

    try {
      final reservationId = _firestore.collection('reservations').doc().id;
      final qrCode = _generateQRCode();

      // Utiliser le début de la journée pour la date afin de faciliter les filtres
      final DateTime dateOnly = DateTime(date.year, date.month, date.day);

      final reservationData = {
        'reservationId': reservationId,
        'userId': currentUserId,
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'date': Timestamp.fromDate(dateOnly),
        'time': time,
        'guests': guests,
        'contactPhone': contactPhone,
        'specialRequests': specialRequests ?? '',
        'selectedDishes': selectedDishes ?? [],
        'status': 'pending', // pending, confirmed, cancelled, completed
        'qrCode': qrCode,
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('reservations')
          .doc(reservationId)
          .set(reservationData);

      // Créer une notification pour le restaurant
      await _notifyRestaurant(restaurantId, reservationId);

      return {
        'success': true,
        'reservationId': reservationId,
        'qrCode': qrCode,
        'message': 'Réservation créée avec succès',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur lors de la réservation: $e',
      };
    }
  }

  // Notifier le restaurant de la nouvelle réservation
  Future<void> _notifyRestaurant(
      String restaurantId, String reservationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(restaurantId)
          .collection('restaurantNotifications')
          .add({
        'type': 'new_reservation',
        'reservationId': reservationId,
        'title': 'Nouvelle réservation',
        'message': 'Une nouvelle réservation a été faite dans votre restaurant',
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Erreur notification restaurant: $e');
    }
  }

  // Obtenir toutes les réservations d'un utilisateur
  Stream<List<Map<String, dynamic>>> getUserReservations() {
    final userId = currentUserId;
    if (userId == null) {
      return Stream.value([]);
    }

    // On retire le orderBy sur createdAt si l'index n'est pas encore créé sur Firebase
    // Ou on s'assure que la requête est simple
    return _firestore
        .collection('reservations')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          ...data,
          'documentId': doc.id,
        };
      }).toList();
      
      // Tri manuel côté client pour éviter les erreurs d'index composite Firebase au début
      docs.sort((a, b) {
        final aTime = (a['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
        final bTime = (b['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
        return bTime.compareTo(aTime);
      });
      
      return docs;
    });
  }

  // Obtenir une réservation spécifique par son ID
  Future<Map<String, dynamic>?> getReservationById(String reservationId) async {
    try {
      final doc =
          await _firestore.collection('reservations').doc(reservationId).get();

      if (!doc.exists) {
        return null;
      }

      final data = doc.data() as Map<String, dynamic>;
      return {
        ...data,
        'documentId': doc.id,
      };
    } catch (e) {
      debugPrint('Erreur getReservationById: $e');
      return null;
    }
  }

  // Annuler une réservation
  Future<Map<String, dynamic>> cancelReservation(String reservationId) async {
    try {
      await _firestore.collection('reservations').doc(reservationId).update({
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'message': 'Réservation annulée',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur lors de l\'annulation: $e',
      };
    }
  }

  // Confirmer une réservation (pour le restaurant)
  Future<Map<String, dynamic>> confirmReservation(String reservationId) async {
    try {
      await _firestore.collection('reservations').doc(reservationId).update({
        'status': 'confirmed',
        'confirmedAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'message': 'Réservation confirmée',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur lors de la confirmation: $e',
      };
    }
  }

  // Obtenir les réservations d'un restaurant
  Stream<List<Map<String, dynamic>>> getRestaurantReservations(
      String restaurantId) {
    return _firestore
        .collection('reservations')
        .where('restaurantId', isEqualTo: restaurantId)
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          ...data,
          'documentId': doc.id,
        };
      }).toList();

      docs.sort((a, b) {
        final aTime = (a['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
        final bTime = (b['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
        return bTime.compareTo(aTime);
      });

      return docs;
    });
  }

  // Vérifier si une réservation est encore valable (dans le futur)
  bool isValidReservation(Timestamp timestamp) {
    final reservationDate = timestamp.toDate();
    return reservationDate.isAfter(DateTime.now());
  }

  // Supprimer une réservation (admin ou après consommation)
  Future<Map<String, dynamic>> deleteReservation(String reservationId) async {
    try {
      await _firestore.collection('reservations').doc(reservationId).delete();

      return {
        'success': true,
        'message': 'Réservation supprimée',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur lors de la suppression: $e',
      };
    }
  }

  // Obtenir les statistiques de réservations pour un restaurant
  Future<Map<String, dynamic>> getReservationStats(String restaurantId) async {
    try {
      final snapshot = await _firestore
          .collection('reservations')
          .where('restaurantId', isEqualTo: restaurantId)
          .get();

      final reservations = snapshot.docs
          .map((doc) => doc.data())
          .toList();

      final total = reservations.length;
      final pending =
          reservations.where((r) => r['status'] == 'pending').length;
      final confirmed =
          reservations.where((r) => r['status'] == 'confirmed').length;
      final cancelled =
          reservations.where((r) => r['status'] == 'cancelled').length;

      return {
        'total': total,
        'pending': pending,
        'confirmed': confirmed,
        'cancelled': cancelled,
        'success': true,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur lors de la récupération des stats: $e',
      };
    }
  }
}
