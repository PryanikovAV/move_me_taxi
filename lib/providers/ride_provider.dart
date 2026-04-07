import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import '../models/ride.dart';

class RideProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Box _cache = Hive.box('rides_cache');

  List<Ride> _rides = [];
  List<Ride> get rides => _rides;

  Future<void> addNewRideToCloud({
    required String passengerId,
    required String start,
    required String end,
    required double price,
    String? driverName,
    String? carInfo,
  }) async {
    try {
      final docRef = _firestore.collection('rides').doc();

      final newRide = Ride(
        id: docRef.id,
        passengerId: passengerId,
        startLocation: start,
        endLocation: end,
        price: price,
        status: 'completed',
        createdAt: DateTime.now(),
        driverName: driverName,
        carInfo: carInfo,
      );

      await docRef.set(newRide.toMap());

      notifyListeners();
    } catch (e) {
      throw Exception('Ошибка сохранения поездки: $e');
    }
  }

    void listenToUserRides(String passengerId) {
      final localData = _cache.get('history_$passengerId');
      if (localData != null) {
        _rides = (localData as List).map((e) => Ride.fromMap(Map<String, dynamic>.from(e), e['id'])).toList();
        notifyListeners();
      }
      _firestore
          .collection('rides')
          .where('passengerId', isEqualTo: passengerId)
          .snapshots()
          .listen((snapshot) {

        _rides = snapshot.docs.map((doc) => Ride.fromMap(doc.data(), doc.id)).toList();
        _rides.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        _cache.put('history_$passengerId', _rides.map((r) => r.toMap()).toList());

        notifyListeners();
      }, onError: (error) {
            print("Ошибка сети: $error. Используем кэш.");
      }
    );
  }

  Future<void> submitRating({
    required String rideId,
    required String driverName,
    required int score,
    String comment = '',
  }) async {
    try {
      await _firestore.collection('ratings').add({
        'rideId': rideId,
        'driverName': driverName,
        'score': score,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('rides').doc(rideId).update({
        'isRated': true,
        'ratingScore': score,
      });
    } catch (e) {
      throw Exception('Ошибка отправки оценки: $e');
    }
  }
}
