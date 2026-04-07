import 'package:cloud_firestore/cloud_firestore.dart';

class Ride {
  final String id;
  final String passengerId;
  final String? driverId;
  final String startLocation;
  final String endLocation;
  final double price;
  final String status;
  final DateTime createdAt;
  final String? driverName;
  final String? carInfo;
  final bool isRated;
  final int? ratingScore;

  Ride({
    required this.id,
    required this.passengerId,
    this.driverId,
    required this.startLocation,
    required this.endLocation,
    required this.price,
    required this.status,
    required this.createdAt,
    this.driverName,
    this.carInfo,
    this.isRated = false,
    this.ratingScore,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'passengerId': passengerId,
      'driverId': driverId ?? '',
      'startLocation': startLocation,
      'endLocation': endLocation,
      'price': price,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'driverName': driverName ?? '',
      'carInfo': carInfo ?? '',
      'isRated': isRated,
      'ratingScore': ratingScore,
    };
  }

  factory Ride.fromMap(Map<String, dynamic> map, String documentId) {
    return Ride(
      id: documentId,
      passengerId: map['passengerId'] ?? '',
      driverId: map['driverId'],
      startLocation: map['startLocation'] ?? '',
      endLocation: map['endLocation'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'completed',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      driverName: map['driverName'],
      carInfo: map['carInfo'],
      isRated: map['isRated'] ?? false,
      ratingScore: map['ratingScore'],
    );
  }
}
