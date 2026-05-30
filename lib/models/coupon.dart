import 'package:cloud_firestore/cloud_firestore.dart';

class Coupon {
  final String id;
  final String ownerId;
  final String businessId;
  final String businessName;
  final String title;
  final String description;
  final String category;
  final String discount;
  final String imageUrl;
  final String address;
  final String phone;
  final DateTime validUntil;
  final int usedCount;
  final bool isActive;

  Coupon({
    required this.id,
    required this.ownerId,
    required this.businessId,
    required this.businessName,
    required this.title,
    required this.description,
    required this.category,
    required this.discount,
    required this.imageUrl,
    required this.address,
    required this.phone,
    required this.validUntil,
    required this.usedCount,
    required this.isActive,
  });

  factory Coupon.fromMap(String id, Map<String, dynamic> data) {
    return Coupon(
      id: id,
      ownerId: data['ownerId'] ?? '',
      businessId: data['businessId'] ?? '',
      businessName: data['businessName'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      discount: data['discount'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      address: data['address'] ?? '',
      phone: data['phone'] ?? '',
      validUntil: (data['validUntil'] as Timestamp).toDate(),
      usedCount: (data['usedCount'] ?? 0) as int,
      isActive: data['isActive'] ?? true,
    );
  }
}