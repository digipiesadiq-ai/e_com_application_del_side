import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderType { ongoing, Completed }

class OrderItem {
  final String name;
  final String imageUrl;
  final String weight;
  final int qty;

  OrderItem({
    required this.name,
    required this.imageUrl,
    required this.weight,
    required this.qty,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
    name: map['name'] ?? '',
    imageUrl: map['imageUrl'] ?? '',
    weight: map['weight'] ?? '',
    qty: map['qty'] ?? 1,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'imageUrl': imageUrl,
    'weight': weight,
    'qty': qty,
  };
}

class OrderModel {
  final String id;
  final String orderNumber;
  // final OrderType type; // meal or store
  final String customerName;
  final String customerPhone;
  final String pickupCenter;
  final String pickupAddress;
  final String deliveryAddress;
  final double deliveryLat;
  final double deliveryLng;
  final List<OrderItem> items;
  final double amount;
  final bool isPaid;
  final String
  status; // pickup_pending | picked_up | out_for_delivery | delivered | failed | rescheduled
  final String mealTime; // Breakfast | Lunch | Dinner
  final DateTime deliveryBy;
  final String assignedPartnerId;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.orderNumber,
    // required this.type,
    required this.customerName,
    required this.customerPhone,
    required this.pickupCenter,
    required this.pickupAddress,
    required this.deliveryAddress,
    this.deliveryLat = 0.0,
    this.deliveryLng = 0.0,
    required this.items,
    required this.amount,
    required this.isPaid,
    required this.status,
    required this.mealTime,
    required this.deliveryBy,
    required this.assignedPartnerId,
    required this.createdAt,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> map) {
    return OrderModel(
      id: id,
      orderNumber: map['order_id'] ?? '',
      // type: (map['type'] ?? 'meal') == 'meal'
      //     ? OrderType.meal
      //     : OrderType.store,
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      pickupCenter: map['pickupCenter'] ?? '',
      pickupAddress: map['pickupAddress'] ?? '',
      deliveryAddress: map['delivery_address'] ?? '',
      deliveryLat: (map['deliveryLat'] ?? 0.0).toDouble(),
      deliveryLng: (map['deliveryLng'] ?? 0.0).toDouble(),
      items: (map['items'] as List<dynamic>? ?? [])
          .map((i) => OrderItem.fromMap(i as Map<String, dynamic>))
          .toList(),
      amount: (map['order_total_price'] ?? 0.0).toDouble(),
      isPaid: map['isPaid'] ?? false,
      status: map['order_status'] ?? 'pickup_pending',
      mealTime: map['mealTime'] ?? 'Lunch',
      deliveryBy: (map['deliveryBy'] as Timestamp?)?.toDate() ?? DateTime.now(),
      assignedPartnerId: map['assignedPartnerId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'order_id': orderNumber,
    //'type': type == OrderType.meal ? 'meal' : 'store',
    'customerName': customerName,
    'customerPhone': customerPhone,
    'pickupCenter': pickupCenter,
    'pickupAddress': pickupAddress,
    'delivery_address': deliveryAddress,
    'deliveryLat': deliveryLat,
    'deliveryLng': deliveryLng,
    'items': items.map((i) => i.toMap()).toList(),
    'order_total_price': amount,
    'isPaid': isPaid,
    'status': status,
    'mealTime': mealTime,
    'deliveryBy': Timestamp.fromDate(deliveryBy),
    'assignedPartnerId': assignedPartnerId,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  // Status display helpers
  String get statusLabel {
    switch (status) {
      case 'pickup_pending':
        return 'Pickup Pending';
      case 'picked_up':
        return 'Picked Up';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      case 'failed':
        return 'Delivery Failed';
      case 'rescheduled':
        return 'Pickup Rescheduled';
      default:
        return status;
    }
  }

  OrderModel copyWith({String? status}) => OrderModel(
    id: id,
    orderNumber: orderNumber,
    // type: type,
    customerName: customerName,
    customerPhone: customerPhone,
    pickupCenter: pickupCenter,
    pickupAddress: pickupAddress,
    deliveryAddress: deliveryAddress,
    deliveryLat: deliveryLat,
    deliveryLng: deliveryLng,
    items: items,
    amount: amount,
    isPaid: isPaid,
    status: status ?? this.status,
    mealTime: mealTime,
    deliveryBy: deliveryBy,
    assignedPartnerId: assignedPartnerId,
    createdAt: createdAt,
  );
}
