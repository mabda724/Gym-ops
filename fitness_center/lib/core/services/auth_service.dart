import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import '../models/models.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;
  final _uuid = const Uuid();

  static const _safeProfileColumns =
      'id,username,full_name,email,phone,avatar_url,branch,branch_id,role,mobile_role,is_active,can_manage_permissions,created_at,last_login,fcm_token';

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<void> initializeSession() async {
    try {
      final session = _client.auth.currentSession;
      if (session != null) {
        var response = await _client
            .from('admin_users')
            .select(_safeProfileColumns)
            .eq('email', session.user.email ?? '')
            .maybeSingle();

        if (response == null) {
          response = await _client
              .from('admin_users')
              .select('*')
              .eq('email', session.user.email ?? '')
              .maybeSingle();
        }

        if (response != null) {
          _currentUser = AppUser.fromJson(response);
        }
      }
    } catch (_) {
    }
  }

  Future<AppUser?> login(String username, String password) async {
    if (username.isEmpty || username.length > 50 || password.isEmpty || password.length > 128) {
      throw Exception('Login failed. Please check your credentials and try again.');
    }
    try {
      final sanitizedUsername = username.replaceAll(RegExp(r'[^a-zA-Z0-9_.@-]'), '');

      // First, look up the user by username to get the actual email
      var userRecord = await _client
          .from('admin_users')
          .select('id, username, email, full_name, mobile_role, is_active')
          .eq('username', sanitizedUsername)
          .maybeSingle();

      if (userRecord == null) return null;

      final isActive = userRecord['is_active'];
      if (isActive != true && isActive != 1) return null;

      // Use the actual email from the database to sign in
      final actualEmail = userRecord['email'] as String?;
      if (actualEmail == null || actualEmail.isEmpty) return null;

      final authResponse = await _client.auth.signInWithPassword(
        email: actualEmail,
        password: password,
      );

      if (authResponse.user != null) {
        var response = await _client
            .from('admin_users')
            .select(_safeProfileColumns)
            .eq('id', userRecord['id'])
            .maybeSingle();

        if (response == null) {
          response = userRecord;
        }

        if (response != null) {
          final isActiveCheck = response['is_active'];
          if (isActiveCheck != true && isActiveCheck != 1) {
            await _client.auth.signOut();
            return null;
          }

          await _client.from('admin_users').update({
            'last_login': DateTime.now().toIso8601String(),
          }).eq('id', response['id']);

          _currentUser = AppUser.fromJson(response);
          await audit(_currentUser!.id, 'login', 'User logged in');
          return _currentUser;
        }
      }
      return null;
    } catch (_) {
      throw Exception('Login failed. Please check your credentials and try again.');
    }
  }

  Future<void> logout() async {
    try {
      if (_currentUser != null) {
        await audit(_currentUser!.id, 'logout', '${_currentUser!.username} logged out');
      }
      await _client.auth.signOut();
      _currentUser = null;
    } catch (e) {
      _currentUser = null;
    }
  }

  Future<void> audit(String userId, String action, [String details = '']) async {
    try {
      await _client.from('audit_log').insert({
        'id': _uuid.v4(),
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
    if (currentPassword.isEmpty || newPassword.isEmpty || newPassword.length < 8) return false;

    try {
      await _client.auth.signInWithPassword(
        email: _currentUser!.email,
        password: currentPassword,
      );
    } catch (_) {
      return false;
    }

    try {
      await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      _currentUser = null;
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> refreshSession() async {
    try {
      await _client.auth.refreshSession();

      final session = _client.auth.currentSession;
      if (session != null && _currentUser != null) {
        var response = await _client
            .from('admin_users')
            .select(_safeProfileColumns)
            .eq('id', _currentUser!.id)
            .maybeSingle();

        if (response == null) {
          response = await _client
              .from('admin_users')
              .select('*')
              .eq('id', _currentUser!.id)
              .maybeSingle();
        }

        if (response != null) {
          _currentUser = AppUser.fromJson(response);
        }
      }
    } catch (_) {
    }
  }

  // Check if user session is valid
  bool isSessionValid() {
    return _client.auth.currentSession != null;
  }

  // ═══════════════════════════════════════════════════════════════
  // RBAC Permission Methods
  // ═══════════════════════════════════════════════════════════════

  /// Check if current user has a specific permission
  Future<bool> hasPermission(String permissionKey) async {
    if (_currentUser == null) return false;
    
    try {
      final response = await _client.rpc('has_permission', params: {
        'p_user_id': _currentUser!.id,
        'p_permission_key': permissionKey,
      });
      
      return response as bool? ?? false;
    } catch (e) {
      // On error, default to false for security
      return false;
    }
  }

  /// Check if current user can manage permissions
  Future<bool> canManagePermissions() async {
    if (_currentUser == null) return false;
    
    try {
      final response = await _client.rpc('can_manage_permissions', params: {
        'p_user_id': _currentUser!.id,
      });
      
      return response as bool? ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Check if current user can access a specific branch
  Future<bool> canAccessBranch(String branchId) async {
    if (_currentUser == null) return false;
    
    try {
      final response = await _client.rpc('can_access_branch', params: {
        'p_user_id': _currentUser!.id,
        'p_branch_id': branchId,
      });
      
      return response as bool? ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Get current user's role
  Future<String?> getUserRole() async {
    if (_currentUser == null) return null;
    
    try {
      final response = await _client.rpc('get_user_role', params: {
        'p_user_id': _currentUser!.id,
      });
      
      return response as String?;
    } catch (e) {
      return _currentUser?.role;
    }
  }

  /// Get current user's branch ID
  String? getCurrentBranchId() {
    return _currentUser?.branch;
  }

  /// Check if user is Developer
  bool isDeveloper() {
    return _currentUser?.role == 'developer';
  }

  /// Check if user is Super Admin
  bool isSuperAdmin() {
    return _currentUser?.role == 'super_admin';
  }

  /// Check if user is Admin
  bool isAdmin() {
    return _currentUser?.role == 'admin';
  }

  /// Check if user is Receptionist
  bool isReceptionist() {
    return _currentUser?.role == 'receptionist';
  }

  /// Check if user is Trainer
  bool isTrainer() {
    return _currentUser?.role == 'trainer';
  }

  /// Check if user is Client
  bool isClient() {
    return _currentUser?.role == 'client';
  }

  /// Grant a custom permission to a user (requires can_manage_permissions)
  Future<bool> grantPermission(String userId, String permissionKey, {bool isAllowed = true}) async {
    if (!(await canManagePermissions())) return false;
    
    try {
      // Check if permission already exists
      final existing = await _client
          .from('user_permissions')
          .select()
          .eq('user_id', userId)
          .eq('permission_key', permissionKey)
          .maybeSingle();

      if (existing != null) {
        // Update existing
        await _client
            .from('user_permissions')
            .update({
              'is_allowed': isAllowed,
              'granted_by': _currentUser!.id,
              'granted_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', userId)
            .eq('permission_key', permissionKey);
      } else {
        // Insert new
        await _client.from('user_permissions').insert({
          'user_id': userId,
          'permission_key': permissionKey,
          'is_allowed': isAllowed,
          'granted_by': _currentUser!.id,
          'granted_at': DateTime.now().toIso8601String(),
        });
      }

      await audit(_currentUser!.id, 'permission_granted', 
          'Permission $permissionKey ${isAllowed ? "granted" : "revoked"} to user $userId');
      
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Revoke a custom permission from a user (requires can_manage_permissions)
  Future<bool> revokePermission(String userId, String permissionKey) async {
    return grantPermission(userId, permissionKey, isAllowed: false);
  }

  /// Get all custom permissions for a user
  Future<List<Map<String, dynamic>>> getUserPermissions(String userId) async {
    try {
      final response = await _client
          .from('user_permissions')
          .select('*, permissions(*)')
          .eq('user_id', userId);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  /// Get all available permissions
  Future<List<Map<String, dynamic>>> getAllPermissions() async {
    try {
      final response = await _client.from('permissions').select('*').order('category');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  /// Get default permissions for a role
  Future<List<Map<String, dynamic>>> getRolePermissions(String role) async {
    try {
      final response = await _client
          .from('role_permissions')
          .select('*, permissions(*)')
          .eq('role', role);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }
}

final authService = AuthService();
