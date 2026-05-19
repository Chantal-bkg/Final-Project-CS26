import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FavoritesService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // Obtenir le document des favoris d'un utilisateur
  Future<DocumentReference> _getUserFavoritesRef() async {
    if (currentUserId == null) {
      throw Exception('Utilisateur non connecté');
    }

    // Vérifier si le document existe, sinon le créer
    final docRef = _firestore.collection('favorites').doc(currentUserId);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'userId': currentUserId,
        'recipes': [],
        'restaurants': [],
        'tutorials': [],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    return docRef;
  }

  // ==================== RECETTES FAVORITES ====================

  Future<bool> isRecipeFavorite(String recipeId) async {
    try {
      final doc = await _getUserFavoritesRef();
      final snapshot = await doc.get();
      final data = snapshot.data() as Map<String, dynamic>;
      final recipes = List<dynamic>.from(data['recipes'] ?? []);
      return recipes.contains(recipeId);
    } catch (e) {
      return false;
    }
  }

  Future<void> toggleRecipeFavorite(String recipeId, String recipeName) async {
    try {
      final doc = await _getUserFavoritesRef();
      final snapshot = await doc.get();
      final data = snapshot.data() as Map<String, dynamic>;
      final recipes = List<dynamic>.from(data['recipes'] ?? []);

      if (recipes.contains(recipeId)) {
        // Retirer des favoris
        await doc.update({
          'recipes': FieldValue.arrayRemove([recipeId]),
        });
      } else {
        // Ajouter aux favoris
        await doc.update({
          'recipes': FieldValue.arrayUnion([recipeId]),
        });

        // Sauvegarder les détails de la recette dans une sous-collection
        await doc.collection('recipeDetails').doc(recipeId).set({
          'recipeId': recipeId,
          'name': recipeName,
          'addedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Erreur toggleRecipeFavorite: $e');
      rethrow;
    }
  }

  Future<List<String>> getFavoriteRecipeIds() async {
    try {
      final doc = await _getUserFavoritesRef();
      final snapshot = await doc.get();
      final data = snapshot.data() as Map<String, dynamic>;
      return List<String>.from(data['recipes'] ?? []);
    } catch (e) {
      return [];
    }
  }

  // ==================== RESTAURANTS FAVORIS ====================

  Future<bool> isRestaurantFavorite(String restaurantId) async {
    try {
      final doc = await _getUserFavoritesRef();
      final snapshot = await doc.get();
      final data = snapshot.data() as Map<String, dynamic>;
      final restaurants = List<dynamic>.from(data['restaurants'] ?? []);
      return restaurants.contains(restaurantId);
    } catch (e) {
      return false;
    }
  }

  Future<void> toggleRestaurantFavorite(
      String restaurantId, String restaurantName) async {
    try {
      final doc = await _getUserFavoritesRef();
      final snapshot = await doc.get();
      final data = snapshot.data() as Map<String, dynamic>;
      final restaurants = List<dynamic>.from(data['restaurants'] ?? []);

      if (restaurants.contains(restaurantId)) {
        await doc.update({
          'restaurants': FieldValue.arrayRemove([restaurantId]),
        });
      } else {
        await doc.update({
          'restaurants': FieldValue.arrayUnion([restaurantId]),
        });

        await doc.collection('restaurantDetails').doc(restaurantId).set({
          'restaurantId': restaurantId,
          'name': restaurantName,
          'addedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Erreur toggleRestaurantFavorite: $e');
      rethrow;
    }
  }

  Future<List<String>> getFavoriteRestaurantIds() async {
    try {
      final doc = await _getUserFavoritesRef();
      final snapshot = await doc.get();
      final data = snapshot.data() as Map<String, dynamic>;
      return List<String>.from(data['restaurants'] ?? []);
    } catch (e) {
      return [];
    }
  }

  // ==================== TUTORIELS FAVORIS ====================

  Future<bool> isTutorialFavorite(String tutorialId) async {
    try {
      final doc = await _getUserFavoritesRef();
      final snapshot = await doc.get();
      final data = snapshot.data() as Map<String, dynamic>;
      final tutorials = List<dynamic>.from(data['tutorials'] ?? []);
      return tutorials.contains(tutorialId);
    } catch (e) {
      return false;
    }
  }

  Future<void> toggleTutorialFavorite(
      String tutorialId, String tutorialTitle) async {
    try {
      final doc = await _getUserFavoritesRef();
      final snapshot = await doc.get();
      final data = snapshot.data() as Map<String, dynamic>;
      final tutorials = List<dynamic>.from(data['tutorials'] ?? []);

      if (tutorials.contains(tutorialId)) {
        await doc.update({
          'tutorials': FieldValue.arrayRemove([tutorialId]),
        });
      } else {
        await doc.update({
          'tutorials': FieldValue.arrayUnion([tutorialId]),
        });

        await doc.collection('tutorialDetails').doc(tutorialId).set({
          'tutorialId': tutorialId,
          'title': tutorialTitle,
          'addedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Erreur toggleTutorialFavorite: $e');
      rethrow;
    }
  }

  Future<List<String>> getFavoriteTutorialIds() async {
    try {
      final doc = await _getUserFavoritesRef();
      final snapshot = await doc.get();
      final data = snapshot.data() as Map<String, dynamic>;
      return List<String>.from(data['tutorials'] ?? []);
    } catch (e) {
      return [];
    }
  }

  // ==================== STREAM POUR UI EN TEMPS RÉEL ====================

  Stream<Map<String, dynamic>> streamFavorites() {
    if (currentUserId == null) {
      return Stream.value({'recipes': [], 'restaurants': [], 'tutorials': []});
    }

    return _firestore
        .collection('favorites')
        .doc(currentUserId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) {
        return {'recipes': [], 'restaurants': [], 'tutorials': []};
      }
      final data = doc.data() as Map<String, dynamic>;
      return {
        'recipes': List<dynamic>.from(data['recipes'] ?? []),
        'restaurants': List<dynamic>.from(data['restaurants'] ?? []),
        'tutorials': List<dynamic>.from(data['tutorials'] ?? []),
      };
    });
  }
}
