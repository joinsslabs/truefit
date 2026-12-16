// Cloud Firestore real-time sync for customer orders, admin-uploaded couture styles, studio settings, and admin roles.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models.dart';

class FirestoreService {
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

  static Future<bool> checkIsAdmin(UserAccount? u) async {
    if (u == null || u.isGuest) return false;
    final email = u.email.trim().toLowerCase();
    if (email.isEmpty) return false;
    if (email == primaryAdminEmail) return true;
    try {
      final doc = await _db.collection('admins').doc(email).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  /// Real-time stream of orders: Admin receives ALL customer orders; customers receive only their own.
  static Stream<List<TailoringOrder>> watchOrders({required String uid, required bool isAdmin}) {
    final Query<Map<String, dynamic>> query = isAdmin
        ? _db.collection('orders')
        : _db.collection('orders').where('customerUid', isEqualTo: uid);
    return query.snapshots().map((snap) {
      final list = <TailoringOrder>[];
      for (final doc in snap.docs) {
        try {
          list.add(TailoringOrder.fromJson(doc.data()));
        } catch (_) {}
      }
      list.sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
      return list;
    });
  }

  static Future<void> createOrder(TailoringOrder order) async {
    await _db.collection('orders').doc(order.id).set(order.toJson());
  }

  static Future<void> updateOrderAsAdmin(TailoringOrder order) async {
    await _db.collection('orders').doc(order.id).update({
      'stage': order.stage,
      'paymentStatus': order.paymentStatus,
      'priceLabel': order.priceLabel,
      'tailorGuidance': order.tailorGuidance,
      'messages': [for (final m in order.messages) m.toJson()],
    });
  }

  static Future<void> appendCustomerMessage(TailoringOrder order) async {
    await _db.collection('orders').doc(order.id).update({
      'messages': [for (final m in order.messages) m.toJson()],
    });
  }

  static Future<void> deleteOrder(String orderId) async {
    await _db.collection('orders').doc(orderId).delete();
  }

  /// Real-time stream of admin-uploaded couture styles (publicly readable).
  static Stream<List<Outfit>> watchStyles() {
    return _db.collection('styles').snapshots().map((snap) {
      final list = <Outfit>[];
      for (final doc in snap.docs) {
        try {
          list.add(Outfit.fromFirestore(doc.data()));
        } catch (_) {}
      }
      list.sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
      return list;
    });
  }

  static Future<void> saveStyle(Outfit style, {required String createdBy}) async {
    await _db.collection('styles').doc(style.id).set(style.toFirestore(createdBy: createdBy));
  }

  static Future<void> deleteStyle(String styleId) async {
    await _db.collection('styles').doc(styleId).delete();
  }

  /// Real-time stream of studio announcement / turnaround settings.
  static Stream<AtelierSettings> watchSettings() {
    return _db.collection('settings').doc('atelier').snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return const AtelierSettings();
      return AtelierSettings.fromFirestore(data);
    });
  }

  static Future<void> saveSettings(AtelierSettings settings) async {
    await _db.collection('settings').doc('atelier').set(settings.toFirestore());
  }

  /// Real-time stream of extra admin emails (Admin only).
  static Stream<List<String>> watchAdmins() {
    return _db.collection('admins').snapshots().map((snap) {
      final emails = <String>{primaryAdminEmail};
      for (final doc in snap.docs) {
        final e = (doc.data()['email'] as String? ?? doc.id).trim().toLowerCase();
        if (e.isNotEmpty) emails.add(e);
      }
      return emails.toList()..sort();
    });
  }

  static Future<void> addAdmin(String email, {required String addedBy}) async {
    final clean = email.trim().toLowerCase();
    await _db.collection('admins').doc(clean).set({
      'email': clean,
      'addedBy': addedBy,
      'addedAtMs': DateTime.now().millisecondsSinceEpoch,
    });
  }

  static Future<void> removeAdmin(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean == primaryAdminEmail) return;
    await _db.collection('admins').doc(clean).delete();
  }

  /// Real-time stream of a signed-in customer's personal workspace (Fit Profiles, Favorites, Sketchpad, AI Gallery, Units).
  static Stream<UserWorkspace?> watchUserWorkspace(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      try {
        return UserWorkspace.fromFirestore(data);
      } catch (_) {
        return null;
      }
    });
  }

  static Future<void> saveUserWorkspace(UserWorkspace workspace) async {
    await _db.collection('users').doc(workspace.uid).set(workspace.toFirestore());
  }

  static Future<void> deleteUserWorkspace(String uid) async {
    await _db.collection('users').doc(uid).delete();
  }
}
