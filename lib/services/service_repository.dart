import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/service_item.dart';

/// All CRUD operations on the Cloud Firestore `services` collection.
class ServiceRepository {
  ServiceRepository(this._db);

  final FirebaseFirestore _db;

  static const String collectionPath = 'services';

  CollectionReference<Map<String, dynamic>> get _services =>
      _db.collection(collectionPath);

  /// READ — live list of the user's services, newest first.
  /// Updates automatically after every create / update / delete.
  Stream<List<ServiceItem>> watchServices(String ownerId) {
    return _services
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs.map(ServiceItem.fromDoc).toList();
      items.sort((a, b) => b.sortDate.compareTo(a.sortDate));
      return items;
    });
  }

  /// CREATE — returns the new document id.
  Future<String> createService({
    required String ownerId,
    required String title,
    required String description,
    required String iconKey,
    required int colorValue,
  }) async {
    final doc = await _services.add({
      'ownerId': ownerId,
      'title': title.trim(),
      'description': description.trim(),
      'iconKey': iconKey,
      'colorValue': colorValue,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  /// UPDATE
  Future<void> updateService({
    required String id,
    required String title,
    required String description,
    required String iconKey,
    required int colorValue,
  }) {
    return _services.doc(id).update({
      'title': title.trim(),
      'description': description.trim(),
      'iconKey': iconKey,
      'colorValue': colorValue,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// DELETE
  Future<void> deleteService(String id) => _services.doc(id).delete();
}
