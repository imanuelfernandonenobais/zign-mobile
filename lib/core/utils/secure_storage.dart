import 'package:flutter/services.dart'; // Import ini penting untuk catch error jika manual
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  SecureStorage._internal();

  static final SecureStorage _instance = SecureStorage._internal();

  factory SecureStorage() => _instance;

  // 1. Definisikan Options Khusus Android
  static AndroidOptions _getAndroidOptions() => const AndroidOptions(
    encryptedSharedPreferences: true, // Menggunakan implementasi yang lebih modern & stabil
    resetOnError: true, // PENTING: Jika dekripsi gagal (BadPadding), otomatis hapus data dan mulai dari awal
  );

  // 2. Masukkan options ke dalam constructor
  final FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: _getAndroidOptions(),
  );

  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      // Fallback manual jika resetOnError gagal menangani
      print("SecureStorage Read Error: $e");
      await _storage.delete(key: key);
      return null;
    }
  }

  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  Future<void> clear() async {
    await _storage.deleteAll();
  }

  // -------------------------
  // BOOLEAN SUPPORT
  // -------------------------

  Future<void> writeBool(String key, bool value) async {
    await _storage.write(key: key, value: value.toString());
  }

  Future<bool?> readBool(String key) async {
    // try-catch block untuk keamanan ekstra
    try {
      final value = await _storage.read(key: key);
      if (value == null) return null;
      return value.toLowerCase() == 'true';
    } catch (e) {
      // Jika error decrypt, anggap null (belum login/set)
      print("SecureStorage ReadBool Error: $e");
      return null;
    }
  }
}