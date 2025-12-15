import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _collectionName = 'contacts';

  // Get all active contacts (not deleted)
  Stream<List<Contact>> getActiveContacts() {
    return _db
        .collection(_collectionName)
        .where('isDeleted', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
          var docs = snapshot.docs;
          // Sort by createdAt descending
          docs.sort((a, b) {
            final dateA = DateTime.parse(a['createdAt']);
            final dateB = DateTime.parse(b['createdAt']);
            return dateB.compareTo(dateA);
          });
          return docs
              .map((doc) => Contact.fromMap(doc.id, doc.data()))
              .toList();
        });
  }

  // Get deleted contacts (recycle bin)
  Stream<List<Contact>> getDeletedContacts() {
    return _db
        .collection(_collectionName)
        .where('isDeleted', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          var docs = snapshot.docs;
          // Sort by deletedAt descending
          docs.sort((a, b) {
            final dateA = a['deletedAt'] != null ? DateTime.parse(a['deletedAt']) : DateTime(1970);
            final dateB = b['deletedAt'] != null ? DateTime.parse(b['deletedAt']) : DateTime(1970);
            return dateB.compareTo(dateA);
          });
          return docs
              .map((doc) => Contact.fromMap(doc.id, doc.data()))
              .toList();
        });
  }

  // Add new contact
  Future<void> addContact(Contact contact) async {
    await _db.collection(_collectionName).add(contact.toMap());
  }

  // Update contact
  Future<void> updateContact(Contact contact) async {
    await _db
        .collection(_collectionName)
        .doc(contact.id)
        .update(contact.toMap());
  }

  // Soft delete (move to recycle bin)
  Future<void> softDeleteContact(String id) async {
    await _db.collection(_collectionName).doc(id).update({
      'isDeleted': true,
      'deletedAt': DateTime.now().toIso8601String(),
    });
  }

  // Restore contact from recycle bin
  Future<void> restoreContact(String id) async {
    await _db.collection(_collectionName).doc(id).update({
      'isDeleted': false,
      'deletedAt': null,
    });
  }

  // Permanently delete contact
  Future<void> permanentlyDeleteContact(String id) async {
    await _db.collection(_collectionName).doc(id).delete();
  }

  // Empty recycle bin (delete all soft deleted contacts)
  Future<void> emptyRecycleBin() async {
    final deletedContacts = await _db
        .collection(_collectionName)
        .where('isDeleted', isEqualTo: true)
        .get();

    final batch = _db.batch();
    for (var doc in deletedContacts.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
