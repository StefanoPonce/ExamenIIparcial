import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final CollectionReference contactsRef =
      FirebaseFirestore.instance.collection('contacts');

  Stream<QuerySnapshot> getContacts() {
    return contactsRef.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> addContact(String name, String phone, String email, bool favorite) {
    return contactsRef.add({
      'name': name,
      'phone': phone,
      'email': email,
      'favorite': favorite,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateContact(String id, Map<String, dynamic> data) {
    return contactsRef.doc(id).update(data);
  }

  Future<void> deleteContact(String id) {
    return contactsRef.doc(id).delete();
  }
}
