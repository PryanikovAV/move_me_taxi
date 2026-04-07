import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/driver.dart';

class DriverProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Driver>> fetchDrivers() async {
    try {
      final snapshot = await _firestore.collection('users').where('role', isEqualTo: 'driver').get();
      return snapshot.docs.map((doc) => Driver.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      throw Exception('Ошибка загрузки водителей: $e');
    }
  }
}
