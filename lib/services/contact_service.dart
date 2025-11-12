import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact.dart';

class ContactService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collection = 'contacts';

  // Crear contacto
  Future<void> addContact(Contact contact) async {
    await _db.collection(_collection).add(contact.toMap());
  }

  // Obtener contactos en tiempo real
  Stream<QuerySnapshot> getContactsStream() {
    return _db
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Obtener un contacto específico
  Future<Contact?> getContact(String id) async {
    final doc = await _db.collection(_collection).doc(id).get();
    if (doc.exists) {
      return Contact.fromFirestore(doc);
    }
    return null;
  }

  // Actualizar contacto
  Future<void> updateContact(String id, Contact contact) async {
    await _db.collection(_collection).doc(id).update(contact.toMap());
  }

  // Eliminar contacto
  Future<void> deleteContact(String id) async {
    await _db.collection(_collection).doc(id).delete();
  }

  // Alternar favorito
  Future<void> toggleFavorite(String id, bool currentValue) async {
    await _db.collection(_collection).doc(id).update({
      'favorite': !currentValue,
    });
  }
}
