import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AuthStateNotifier extends ChangeNotifier {
  bool _isSessionExpired = false;
  bool get isSessionExpired => _isSessionExpired;

  void sessionExpired() {
    print('🚨 Session expired! Notifying app...');
    _isSessionExpired = true;
    notifyListeners();
  }

  void resetState() {
    _isSessionExpired = false;
    notifyListeners();
  }
}