import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoneService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'contacts';

  Future<void> addContact(Map<String, dynamic> contact) async {
    final data = Map<String, dynamic>.from(contact);
    if (!data.containsKey('createdAt')) data['createdAt'] = DateTime.now();
    if (!data.containsKey('favorite')) data['favorite'] = false;
    await _db.collection(_collection).add(data);
  }

  Stream<QuerySnapshot> getContactsStream() {
    return _db
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> updateContact(String id, Map<String, dynamic> data) async {
    await _db.collection(_collection).doc(id).update(data);
  }

  Future<void> deleteContact(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }

  Future<void> toggleFavorite(String id, bool currentValue) async {
    await _db.collection(_collection).doc(id).update({
      'favorite': !currentValue,
    });
  }
}
