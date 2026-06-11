import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/permission.dart';

class PermissionService {
  final SupabaseClient _client = Supabase.instance.client;

  // Get all permissions
  Future<List<Permission>> getAllPermissions() async {
    try {
      final response = await _client.from('permissions').select('*');
      return response.map((json) => Permission.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch permissions: $e');
    }
  }

  // Get permission by ID
  Future<Permission?> getPermissionById(String id) async {
    try {
      final response = await _client.from('permissions').select('*').eq('id', id).maybeSingle();
      if (response == null) return null;
      return Permission.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to fetch permission: $e');
    }
  }

  // Get permissions by module
  Future<List<Permission>> getPermissionsByModule(String module) async {
    try {
      final response = await _client.from('permissions').select('*').eq('module', module);
      return response.map((json) => Permission.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch permissions by module: $e');
    }
  }

  // Create permission
  Future<Permission> createPermission(Permission permission) async {
    try {
      final response = await _client.from('permissions').insert(permission.toJson()).select().single();
      return Permission.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to create permission: $e');
    }
  }

  // Update permission
  Future<Permission> updatePermission(Permission permission) async {
    try {
      final response = await _client.from('permissions').update(permission.toJson()).eq('id', permission.id).select().single();
      return Permission.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to update permission: $e');
    }
  }

  // Delete permission
  Future<void> deletePermission(String id) async {
    try {
      await _client.from('permissions').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete permission: $e');
    }
  }

  // Get all roles
  Future<List<Role>> getAllRoles() async {
    try {
      final response = await _client.from('roles').select('*');
      return response.map((json) => Role.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      throw Exception('Failed to fetch roles: $e');
    }
  }

  // Get role by ID
  Future<Role?> getRoleById(String id) async {
    try {
      final response = await _client.from('roles').select('*').eq('id', id).maybeSingle();
      if (response == null) return null;
      return Role.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to fetch role: $e');
    }
  }

  // Create role
  Future<Role> createRole(Role role) async {
    try {
      final response = await _client.from('roles').insert(role.toJson()).select().single();
      return Role.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to create role: $e');
    }
  }

  // Update role
  Future<Role> updateRole(Role role) async {
    try {
      final response = await _client.from('roles').update(role.toJson()).eq('id', role.id).select().single();
      return Role.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to update role: $e');
    }
  }

  // Delete role
  Future<void> deleteRole(String id) async {
    try {
      await _client.from('roles').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete role: $e');
    }
  }

  // Get user permissions
  Future<UserPermission?> getUserPermissions(String userId) async {
    try {
      final response = await _client.from('user_permissions').select('*').eq('user_id', userId).maybeSingle();
      if (response == null) return null;
      return UserPermission.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to fetch user permissions: $e');
    }
  }

  // Assign role to user
  Future<void> assignRoleToUser(String userId, String roleId) async {
    try {
      final userPerms = await getUserPermissions(userId);
      if (userPerms == null) {
        await _client.from('user_permissions').insert({
          'user_id': userId,
          'role_ids': [roleId],
          'custom_permission_ids': [],
        });
      } else {
        final roleIds = [...userPerms.roleIds];
        if (!roleIds.contains(roleId)) {
          roleIds.add(roleId);
          await _client.from('user_permissions').update({
            'role_ids': roleIds,
          }).eq('user_id', userId);
        }
      }
    } catch (e) {
      throw Exception('Failed to assign role to user: $e');
    }
  }

  // Remove role from user
  Future<void> removeRoleFromUser(String userId, String roleId) async {
    try {
      final userPerms = await getUserPermissions(userId);
      if (userPerms != null) {
        final roleIds = userPerms.roleIds.where((id) => id != roleId).toList();
        await _client.from('user_permissions').update({
          'role_ids': roleIds,
        }).eq('user_id', userId);
      }
    } catch (e) {
      throw Exception('Failed to remove role from user: $e');
    }
  }

  // Check if user has permission
  Future<bool> hasPermission(String userId, String permissionName) async {
    try {
      final userPerms = await getUserPermissions(userId);
      if (userPerms == null) return false;

      // Check custom permissions
      if (userPerms.customPermissionIds.contains(permissionName)) {
        return true;
      }

      // Check role permissions
      for (final roleId in userPerms.roleIds) {
        final role = await getRoleById(roleId);
        if (role != null) {
          for (final permId in role.permissionIds) {
            final perm = await getPermissionById(permId);
            if (perm != null && perm.name == permissionName) {
              return true;
            }
          }
        }
      }

      return false;
    } catch (e) {
      throw Exception('Failed to check permission: $e');
    }
  }

  // Get all user permissions (combined from roles and custom)
  Future<List<Permission>> getAllUserPermissions(String userId) async {
    try {
      final userPerms = await getUserPermissions(userId);
      if (userPerms == null) return [];

      final Set<String> permissionIds = {...userPerms.customPermissionIds};

      // Add permissions from roles
      for (final roleId in userPerms.roleIds) {
        final role = await getRoleById(roleId);
        if (role != null) {
          permissionIds.addAll(role.permissionIds);
        }
      }

      // Fetch all permissions
      final permissions = <Permission>[];
      for (final permId in permissionIds) {
        final perm = await getPermissionById(permId);
        if (perm != null) {
          permissions.add(perm);
        }
      }

      return permissions;
    } catch (e) {
      throw Exception('Failed to fetch user permissions: $e');
    }
  }
}
