import 'package:cloud_firestore/cloud_firestore.dart';

class AppCatalogService {
  AppCatalogService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<String>> restaurantCities() {
    return _firestore.collection('profiles').snapshots().map(
      (snapshot) {
        final values = snapshot.docs
            .map((doc) => (doc.data()['city'] ?? '').toString().trim())
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
        return values;
      },
    );
  }

  Stream<List<String>> restaurantSpecialties() {
    return _firestore.collection('profiles').snapshots().map(
      (snapshot) {
        final values = snapshot.docs
            .map((doc) => (doc.data()['specialty'] ?? '').toString().trim())
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
        return values;
      },
    );
  }

  Stream<List<String>> recipeCategories() {
    return _firestore.collection('dishes').snapshots().map(
      (snapshot) {
        final values = snapshot.docs
            .map((doc) => (doc.data()['category'] ?? '').toString().trim())
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
        return values;
      },
    );
  }

  Stream<List<String>> tutorialCategories() {
    return _firestore.collection('learning_tutorials').snapshots().map(
      (snapshot) {
        final values = snapshot.docs
            .map((doc) => (doc.data()['category'] ?? '').toString().trim())
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
        return values;
      },
    );
  }

  static List<String> withAllOption(
    List<String> values, {
    String allLabel = 'Toutes',
  }) {
    return [allLabel, ...values.where((value) => value != allLabel)];
  }

  static List<String> reservationSlotsFor(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final isWeekend =
        normalized.weekday == DateTime.friday || normalized.weekday == DateTime.saturday;

    final slots = <String>[];
    void addRange({
      required int startHour,
      required int endHour,
      int everyMinutes = 30,
    }) {
      for (var minutes = startHour * 60;
          minutes <= endHour * 60;
          minutes += everyMinutes) {
        final hour = (minutes ~/ 60).toString().padLeft(2, '0');
        final minute = (minutes % 60).toString().padLeft(2, '0');
        slots.add('$hour:$minute');
      }
    }

    addRange(startHour: 11, endHour: 14);
    addRange(startHour: isWeekend ? 18 : 18, endHour: isWeekend ? 22 : 21);
    return slots;
  }
}
