import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();
  
  User? _currentUser;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialize - check if user is already logged in
  Future<void> initialize() async {
    firebase_auth.User? firebaseUser = _authService.currentUser;
    if (firebaseUser != null) {
      final profile = await _authService.getUserProfile();
      if (profile != null) {
        _currentUser = User(
          id: profile['uid'],
          name: profile['name'],
          email: profile['email'],
          phoneNumber: profile['phone'],
          companyName: profile['business_name'],
          createdAt: (profile['createdAt'] != null) 
              ? (profile['createdAt'] as Timestamp).toDate() 
              : DateTime.now(),
        );
        _isLoggedIn = true;
        notifyListeners();
      }
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.login(
        email: email,
        password: password,
      );

      if (response['success']) {
        final userData = response['user'];
        _currentUser = User(
          id: userData['uid'],
          name: userData['name'],
          email: userData['email'],
          phoneNumber: userData['phone'],
          companyName: userData['business_name'],
          createdAt: (userData['createdAt'] != null) 
              ? (userData['createdAt'] as Timestamp).toDate() 
              : DateTime.now(),
        );
        _isLoggedIn = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, String businessName, {String? phone}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.register(
        name: name,
        email: email,
        password: password,
        phone: phone ?? '',
      );

      if (response['success']) {
        final userData = response['user'];
        _currentUser = User(
          id: userData['uid'],
          name: userData['name'],
          email: userData['email'],
          phoneNumber: userData['phone'],
          companyName: businessName,
          createdAt: DateTime.now(),
        );
        _isLoggedIn = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  void updateProfile(User user) {
    _currentUser = user;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
