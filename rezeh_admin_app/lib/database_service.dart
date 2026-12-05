import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> getOrders() {
    return _db.collection('delivery_groups').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Future<void> updateOrderStatus(String id, String status) {
    return _db.collection('delivery_groups').doc(id).update({'status': status});
  }

  Stream<List<Map<String, dynamic>>> getMerchants() {
    return _db.collection('merchants').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Future<void> toggleMerchantStatus(String id, bool isActive) {
    return _db.collection('merchants').doc(id).update({'isActive': isActive});
  }

  Future<void> addMerchant(String name) {
    return _db.collection('merchants').add({
      'name': name,
      'isActive': true,
      'location': 'Bhiria Road',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> getRiders() {
    return _db.collection('riders').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Future<void> addRider(String name) {
    return _db.collection('riders').add({
      'name': name,
      'status': 'Online',
      'earnings': 0.0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> getApprovals() {
    return _db.collection('approvals').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList());
  }

  Future<void> processApproval(String id, bool approved) {
    if (approved) {
      // Logic to move from approvals to merchants/riders would go here.
    }
    return _db.collection('approvals').doc(id).delete();
  }
}
