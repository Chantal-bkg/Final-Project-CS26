import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DailyMenuRepository {
  DailyMenuRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static String dateId(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  DocumentReference<Map<String, dynamic>> menuRef({
    required String restaurantId,
    required DateTime date,
  }) {
    return _firestore
        .collection('profiles')
        .doc(restaurantId)
        .collection('dailyMenus')
        .doc(dateId(date));
  }

  Future<DailyMenu?> getMenu({
    required String restaurantId,
    required DateTime date,
  }) async {
    final snapshot =
        await menuRef(restaurantId: restaurantId, date: date).get();
    if (!snapshot.exists) return null;

    final data = snapshot.data() ?? <String, dynamic>{};
    return DailyMenu.fromFirestore(
      id: snapshot.id,
      date: date,
      data: data,
    );
  }

  Future<void> saveMenu({
    required String restaurantId,
    required DateTime date,
    required List<Map<String, dynamic>> items,
    String? updatedBy,
  }) {
    return menuRef(restaurantId: restaurantId, date: date).set({
      'date': Timestamp.fromDate(date),
      'dateId': dateId(date),
      'items': items,
      'updatedAt': FieldValue.serverTimestamp(),
      if (updatedBy != null) 'updatedBy': updatedBy,
    }, SetOptions(merge: true));
  }
}

class DailyMenu {
  final String id;
  final DateTime date;
  final List<Map<String, dynamic>> items;

  const DailyMenu({
    required this.id,
    required this.date,
    required this.items,
  });

  factory DailyMenu.fromFirestore({
    required String id,
    required DateTime date,
    required Map<String, dynamic> data,
  }) {
    final rawDate = data['date'];
    final resolvedDate = rawDate is Timestamp ? rawDate.toDate() : date;

    return DailyMenu(
      id: id,
      date: resolvedDate,
      items: List<Map<String, dynamic>>.from(data['items'] ?? const []),
    );
  }
}
