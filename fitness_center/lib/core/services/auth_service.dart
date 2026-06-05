import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/models.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<AppUser?> login(String username, String password) async {
    try {
      final hashed = sha256.convert(utf8.encode(password)).toString();
      final response = await _client
          .from('admin_users')
          .select('*')
          .eq('username', username)
          .maybeSingle();

      if (response == null) return null;

      final isActive = response['is_active'];
      if (isActive != true && isActive != 1) return null;

      if (response['password_hash'] != hashed) return null;

      await _client.from('admin_users').update({
        'last_login': DateTime.now().toIso8601String(),
      }).eq('id', response['id']);

      _currentUser = AppUser.fromJson(response);
      return _currentUser;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<void> logout() async {
    try {
      if (_currentUser != null) {
        await audit(_currentUser!.id, 'logout', '${_currentUser!.username} logged out');
      }
      _currentUser = null;
    } catch (e) {
      _currentUser = null;
    }
  }

  Future<void> audit(String userId, String action, [String details = '']) async {
    try {
      await _client.from('audit_log').insert({
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'user_id': userId,
        'action': action,
        'details': details,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Silently fail audit logging
    }
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    if (_currentUser == null) return false;

    try {
      final currentHashed = sha256.convert(utf8.encode(currentPassword)).toString();
      if (_currentUser!.passwordHash != currentHashed) return false;

      final newHashed = sha256.convert(utf8.encode(newPassword)).toString();
      await _client.from('admin_users').update({
        'password_hash': newHashed,
      }).eq('id', _currentUser!.id);

      await audit(_currentUser!.id, 'password_changed', 'Password changed');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> refreshSession() async {
    try {
      if (_currentUser != null) {
        final response = await _client
            .from('admin_users')
            .select('*')
            .eq('id', _currentUser!.id)
            .maybeSingle();

        if (response != null) {
          _currentUser = AppUser.fromJson(response);
        }
      }
    } catch (e) {
      // Silently fail
    }
  }
}

final authService = AuthService();
