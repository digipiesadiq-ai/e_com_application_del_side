import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/order_model.dart';

class OrdersProvider extends ChangeNotifier {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  List<OrderModel> _orders = [];
  OrderType _selectedTab = OrderType.ongoing;
  DateTime _selectedDate = DateTime.now();
  String? _expandedOrderId;
  bool _isLoading = false;
  String? _error;

  List<OrderModel> get orders => _orders;
  OrderType get selectedTab => _selectedTab;
  DateTime get selectedDate => _selectedDate;
  String? get expandedOrderId => _expandedOrderId;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<OrderModel> get filteredOrders {
    return _orders.where((o) {
      final sameDate =
          o.createdAt.year == _selectedDate.year &&
          o.createdAt.month == _selectedDate.month &&
          o.createdAt.day == _selectedDate.day;

      if (!sameDate) return false;

      if (_selectedTab == OrderType.ongoing) {
        return o.status != 'delivered';
      }

      if (_selectedTab == OrderType.Completed) {
        return o.status == 'delivered';
      }

      return true;
    }).toList();
  }

  // List<OrderModel> get filteredOrders => _orders
  //     .where(
  //       (o) =>
  //           //o.type == _selectedTab &&
  //           o.createdAt.year == _selectedDate.year &&
  //           o.createdAt.month == _selectedDate.month &&
  //           o.createdAt.day == _selectedDate.day,
  //     )
  //     .toList();

  OrderModel? get expandedOrder => _expandedOrderId == null
      ? null
      : _orders.firstWhere(
          (o) => o.id == _expandedOrderId,
          orElse: () => _orders.first,
        );

  bool _isActive = false;
  bool get isActive => _isActive;

  String? get _uid => _auth.currentUser?.uid;

  Future<void> loadSwitch() async {
    if (_uid == null) return;
    final doc = await _firestore
        .collection("delivery_partners")
        .doc(_uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('switchValue')) {
      _isActive = doc['switchValue'];
      notifyListeners();
    }
  }

  Future<void> toggleSwitch(bool value) async {
    if (_uid == null) return;

    _isActive = value;
    notifyListeners();

    await _firestore.collection("delivery_partners").doc(_uid).set({
      "switchValue": value,
    }, SetOptions(merge: true));
  }

  // /// Load switch value for current user
  // Future<void> loadSwitch() async {
  //   if (_uid == null) return;
  //
  //   final doc = await _firestore
  //       .collection('users')
  //       .doc(_uid)
  //       .get();
  //
  //   if (doc.exists && doc.data()!.containsKey('switchValue')) {
  //     _isOn = doc['switchValue'];
  //     notifyListeners();
  //   }
  // }
  //
  // /// Update switch value for current user
  // Future<void> toggleSwitch(bool value) async {
  //   if (_uid == null) return;
  //
  //   _isOn = value;
  //   notifyListeners();
  //
  //   await _firestore
  //       .collection('users')
  //       .doc(_uid)
  //       .set({
  //     'switchValue': value,
  //   }, SetOptions(merge: true));
  // }

  // ─── Listen to orders stream ────────────────────────────────
  void startListening() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      print("UID IS NULL");
      return;
    }

    // print("Listening for UID: $uid");

    _firestore
        .collection('orders')
        .where('assigned_to', isEqualTo: uid)
        // .orderBy('createdAt', descending: true)
        //.where('order_status', isNotEqualTo: 'delivered')
        .snapshots()
        .listen(
          (snapshot) {
            //  print("ORDERS FOUND: ${snapshot.docs.length}");

            _orders = snapshot.docs
                .map(
                  (doc) => OrderModel.fromMap(
                    doc.id,
                    doc.data() as Map<String, dynamic>,
                  ),
                )
                .toList();

            notifyListeners();
          },
          onError: (e) {
            //   print("ERROR: $e");
            _error = e.toString();
            notifyListeners();
          },
        );
  }

  // ─── Tab switch ──────────────────────────────────────────────
  void setTab(OrderType type) {
    _selectedTab = type;
    _expandedOrderId = null;
    notifyListeners();
  }

  // ─── Date change ─────────────────────────────────────────────
  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  // ─── Expand/collapse order card ──────────────────────────────
  void toggleExpand(String orderId) {
    _expandedOrderId = _expandedOrderId == orderId ? null : orderId;
    notifyListeners();
  }

  // ─── Update order status ─────────────────────────────────────
  /// Update status based on dropdown
  Future<void> updateStatus(String orderId, String newStatus) async {
    final docRef = _firestore.collection('orders').doc(orderId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);

      if (!snapshot.exists) {
        throw Exception("Order not found");
      }

      final data = snapshot.data() as Map<String, dynamic>;
      final currentStatus = data['order_status'];

      if (!_isValidTransition(currentStatus, newStatus)) {
        throw Exception("Invalid status change: $currentStatus → $newStatus");
      }

      transaction.update(docRef, {
        'order_status': newStatus,
        '${newStatus}_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Strict status transition validation
  bool _isValidTransition(String current, String next) {
    const allowedTransitions = {
      'assigned': ['pickup_pending'],
      'pickup_pending': ['picked_up'],
      'picked_up': ['out_for_delivery'],
      'out_for_delivery': ['delivered', 'failed'],
    };

    if (!allowedTransitions.containsKey(current)) return false;
    return allowedTransitions[current]!.contains(next);
  }

  /// Optional helper
  Future<void> confirmPickup(String orderId) async {
    await updateStatus(orderId, 'picked_up');
  }
}

class OrderStatusFlow {
  static const Map<String, List<String>> transitions = {
    'assigned': ['pickup_pending'],
    'pickup_pending': ['picked_up'],
    'picked_up': ['out_for_delivery'],
    'out_for_delivery': ['delivered', 'failed'],
    'delivered': [],
    'failed': [],
  };

  static List<String> next(String current) {
    return transitions[current] ?? [];
  }

  static String label(String status) {
    switch (status) {
      case 'assigned':
        return 'Assigned';
      case 'pickup_pending':
        return 'Pickup Pending';
      case 'picked_up':
        return 'Picked Up';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      case 'failed':
        return 'Failed / Rescheduled';
      default:
        return status;
    }
  }
}
