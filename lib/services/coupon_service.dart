
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/coupon.dart';

class CouponService {
  final FirebaseFirestore _firestore;

  CouponService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<Coupon>> getCoupons() {
    return _firestore.collection('coupons').snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          return Coupon.fromMap({
            ...doc.data(),
            'id': doc.id,
          });
        }).toList();
      },
    );
  }

  Future<void> addCoupon(Coupon coupon) async {
    final docRef = _firestore.collection('coupons').doc();
    await docRef.set({
      ...coupon.toMap(),
      'id': docRef.id,
    });
  }

  Future<void> updateCoupon(Coupon coupon) async {
    await _firestore
        .collection('coupons')
        .doc(coupon.id)
        .update(coupon.toMap());
  }

  Future<void> deleteCoupon(String couponId) async {
    await _firestore.collection('coupons').doc(couponId).delete();
  }

  Future<Coupon?> validateCoupon(String code) async {
    final snapshot = await _firestore
        .collection('coupons')
        .where('code', isEqualTo: code.trim().toUpperCase())
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final coupon = Coupon.fromMap({
      ...snapshot.docs.first.data(),
      'id': snapshot.docs.first.id,
    });

    if (coupon.expiryDate.isBefore(DateTime.now())) return null;

    return coupon;
  }
}
