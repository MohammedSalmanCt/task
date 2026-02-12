import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String? id;
  final List<Map<String, dynamic>> items; // Cart items
  final int totalAmount;
  final String paymentMethod;
  final DateTime createdAt;
  final DocumentReference? reference;

  //<editor-fold desc="Data Methods">
  const OrderModel({
    this.id,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.createdAt,
     this.reference,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          items == other.items &&
          totalAmount == other.totalAmount &&
          paymentMethod == other.paymentMethod &&
          createdAt == other.createdAt &&
          reference == other.reference);

  @override
  int get hashCode =>
      id.hashCode ^
      items.hashCode ^
      totalAmount.hashCode ^
      paymentMethod.hashCode ^
      createdAt.hashCode ^
      reference.hashCode;

  @override
  String toString() {
    return 'OrderModel{' +
        ' id: $id,' +
        ' items: $items,' +
        ' totalAmount: $totalAmount,' +
        ' paymentMethod: $paymentMethod,' +
        ' createdAt: $createdAt,' +
        ' reference: $reference,' +
        '}';
  }

  OrderModel copyWith({
    String? id,
    List<Map<String, dynamic>>? items,
    int? totalAmount,
    String? paymentMethod,
    DateTime? createdAt,
    DocumentReference? reference,
  }) {
    return OrderModel(
      id: id ?? this.id,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      reference: reference ?? this.reference,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'items': this.items,
      'totalAmount': this.totalAmount,
      'paymentMethod': this.paymentMethod,
      'createdAt': this.createdAt,
      'reference': this.reference,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] ??"",
      items: map['items'] as List<Map<String, dynamic>>,
      totalAmount: map['totalAmount'] ??0,
      paymentMethod: map['paymentMethod']??"",
      createdAt: map['createdAt'] as DateTime,
      reference: map['reference'] != null ? map['reference'] : null,
    );
  }

  //</editor-fold>
}
