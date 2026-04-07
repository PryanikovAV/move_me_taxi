import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import '../models/user.dart';

class UserProvider extends ChangeNotifier {
  User? _currentUser;
  User? get currentUser => _currentUser;

  final auth.FirebaseAuth _firebaseAuth = auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Box _userCache = Hive.box('user_cache');

  Future<bool> tryAutoLogin() async {
    try {
      final authUser = _firebaseAuth.currentUser;
      if (authUser != null) {
        await fetchUserData(authUser.uid);
        return _currentUser != null;
      }
      return false;
    } catch (e) {
      print('Ошибка авто-входа: $e');
      return false;
    }
  }

  Future<void> fetchUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get().timeout(const Duration(seconds: 3));
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        _currentUser = User(
          id: uid,
          role: data['role'] ?? 'passenger',
          name: data['name'] ?? 'Без имени',
          phone: data['phone'] ?? '',
          email: data['email'] ?? '',
          rating: (data['rating'] ?? 5.0).toDouble(),
        );

        _userCache.put('profile_$uid', {
          'role': _currentUser!.role,
          'name': _currentUser!.name,
          'phone': _currentUser!.phone,
          'email': _currentUser!.email,
          'rating': _currentUser!.rating,
        });

        notifyListeners();
      }
    } catch (e) {
      final cachedData = _userCache.get('profile_$uid');
      if (cachedData != null) {
        _currentUser = User(
          id: uid,
          role: cachedData['role'],
          name: cachedData['name'],
          phone: cachedData['phone'],
          email: cachedData['email'],
          rating: cachedData['rating'],
        );
        notifyListeners();
      } else {
        throw Exception('Нет сети и нет локального кэша профиля');
      }
    }
  }

  Future<void> registerUser(String email, String password, String name, String phone, String role, String carModel, String carNumber) async {
    try {
      auth.UserCredential cred = await _firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);

      await _firestore.collection('users').doc(cred.user!.uid).set({
        'id': cred.user!.uid,
        'email': email,
        'name': name,
        'phone': phone,
        'role': role,
        'rating': 5.0,
        'carModel': role == 'driver' ? carModel : '',
        'carNumber': role == 'driver' ? carNumber : '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await fetchUserData(cred.user!.uid);
    } catch (e) {
      throw Exception('Ошибка регистwрации: $e');
    }
  }

  Future<void> loginUser(String email, String password) async {
    try {
      auth.UserCredential cred = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await fetchUserData(cred.user!.uid);
    } catch (e) {
      throw Exception('Ошибка входа: неверный email или пароль');
    }
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    _currentUser = null;
    notifyListeners();
  }
}
