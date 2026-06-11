import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/member.dart';

/// Repository for Member data access.
///
/// Abstracts Supabase operations behind a clean API.
/// Each method is responsible for one query/operation only.
/// Error wrapping converts Supabase exceptions into domain-friendly errors.
class MemberRepository {
  final SupabaseClient _client;

  MemberRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  // ─── Read ───────────────────────────────────────────────────────

  /// Returns all members ordered by creation date (newest first).
  Future<List<Member>> getAll() async {
    try {
      final response = await _client
          .from('members')
          .select('*')
          .order('created_at', ascending: false);
      return (response as List)
          .map((json) => Member.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw MemberRepositoryException('Failed to fetch members: $e');
    }
  }

  /// Returns members filtered by branch.
  Future<List<Member>> getByBranch(String branchId) async {
    try {
      final response = await _client
          .from('members')
          .select('*')
          .eq('branch', branchId)
          .order('created_at', ascending: false);
      return (response as List)
          .map((json) => Member.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw MemberRepositoryException('Failed to fetch members by branch: $e');
    }
  }

  /// Returns members filtered by status.
  Future<List<Member>> getByStatus(String status) async {
    try {
      final response = await _client
          .from('members')
          .select('*')
          .eq('status', status)
          .order('created_at', ascending: false);
      return (response as List)
          .map((json) => Member.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw MemberRepositoryException('Failed to fetch members by status: $e');
    }
  }

  /// Returns a single member by ID, or null if not found.
  Future<Member?> getById(String id) async {
    try {
      final response =
          await _client.from('members').select('*').eq('id', id).maybeSingle();
      if (response == null) return null;
      return Member.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw MemberRepositoryException('Failed to fetch member: $e');
    }
  }

  /// Returns a single member by system ID (e.g. FC-000001).
  Future<Member?> getBySystemId(String systemId) async {
    try {
      final response = await _client
          .from('members')
          .select('*')
          .eq('system_id', systemId)
          .maybeSingle();
      if (response == null) return null;
      return Member.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw MemberRepositoryException('Failed to fetch member by system ID: $e');
    }
  }

  /// Returns the count of members, optionally filtered by branch.
  Future<int> count({String? branchId}) async {
    try {
      var query = _client.from('members').select('id');
      if (branchId != null) {
        query = query.eq('branch', branchId);
      }
      final response = await query;
      return (response as List).length;
    } catch (e) {
      throw MemberRepositoryException('Failed to count members: $e');
    }
  }

  /// Returns the count of active members.
  Future<int> countActive({String? branchId}) async {
    try {
      var query = _client.from('members').select('id').eq('status', 'active');
      if (branchId != null) {
        query = query.eq('branch', branchId);
      }
      final response = await query;
      return (response as List).length;
    } catch (e) {
      throw MemberRepositoryException('Failed to count active members: $e');
    }
  }

  /// Generates the next system ID in format FC-XXXXXX.
  Future<String> generateNextSystemId() async {
    try {
      final response = await _client
          .from('members')
          .select('system_id')
          .like('system_id', 'FC-%')
          .order('system_id', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response != null && response['system_id'] != null) {
        try {
          final n = int.parse(response['system_id'].split('-')[1]) + 1;
          return 'FC-${n.toString().padLeft(6, '0')}';
        } catch (_) {
          return 'FC-000001';
        }
      }
      return 'FC-000001';
    } catch (e) {
      throw MemberRepositoryException('Failed to generate system ID: $e');
    }
  }

  /// Returns members matching a search query (name, email, or system ID).
  Future<List<Member>> search(String query) async {
    try {
      final response = await _client
          .from('members')
          .select('*')
          .or('first_name.ilike.%$query%,last_name.ilike.%$query%,email.ilike.%$query%,system_id.ilike.%$query%')
          .order('created_at', ascending: false);
      return (response as List)
          .map((json) => Member.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw MemberRepositoryException('Failed to search members: $e');
    }
  }

  // ─── Write ──────────────────────────────────────────────────────

  /// Creates a new member. Returns the created member.
  Future<Member> create(Member member) async {
    try {
      final response = await _client
          .from('members')
          .insert(member.toJson())
          .select()
          .single();
      return Member.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw MemberRepositoryException('Failed to create member: $e');
    }
  }

  /// Updates a member by ID. Returns the updated member.
  Future<Member> update(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client
          .from('members')
          .update(data)
          .eq('id', id)
          .select()
          .single();
      return Member.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw MemberRepositoryException('Failed to update member: $e');
    }
  }

  /// Updates member status.
  Future<Member> updateStatus(String id, String status) async {
    return update(id, {'status': status});
  }

  /// Blocks a member with a reason.
  Future<Member> block(String id, String reason) async {
    return update(id, {
      'status': 'blocked',
      'is_blocked': true,
      'blocked_reason': reason,
      'blocked_at': DateTime.now().toIso8601String(),
    });
  }

  /// Unblocks a member.
  Future<Member> unblock(String id) async {
    return update(id, {
      'status': 'active',
      'is_blocked': false,
      'blocked_reason': null,
      'unblocked_at': DateTime.now().toIso8601String(),
    });
  }

  /// Deletes a member by ID.
  Future<void> delete(String id) async {
    try {
      await _client.from('members').delete().eq('id', id);
    } catch (e) {
      throw MemberRepositoryException('Failed to delete member: $e');
    }
  }

  // ─── Aggregations ───────────────────────────────────────────────

  /// Returns member counts grouped by status.
  Future<Map<String, int>> countByStatus({String? branchId}) async {
    try {
      final members = await getAll();
      final filtered = branchId != null
          ? members.where((m) => m.branch == branchId).toList()
          : members;

      final counts = <String, int>{};
      for (final m in filtered) {
        counts[m.status] = (counts[m.status] ?? 0) + 1;
      }
      return counts;
    } catch (e) {
      throw MemberRepositoryException('Failed to count by status: $e');
    }
  }

  /// Returns member counts grouped by branch.
  Future<Map<String, int>> countByBranch() async {
    try {
      final members = await getAll();
      final counts = <String, int>{};
      for (final m in members) {
        if (m.branch.isNotEmpty) {
          counts[m.branch] = (counts[m.branch] ?? 0) + 1;
        }
      }
      return counts;
    } catch (e) {
      throw MemberRepositoryException('Failed to count by branch: $e');
    }
  }

  /// Returns member counts grouped by subscription plan.
  Future<Map<String, int>> countByPlan({String? branchId}) async {
    try {
      final members = await getAll();
      final filtered = branchId != null
          ? members.where((m) => m.branch == branchId).toList()
          : members;

      final counts = <String, int>{};
      for (final m in filtered) {
        if (m.subscriptionPlan.isNotEmpty) {
          counts[m.subscriptionPlan] = (counts[m.subscriptionPlan] ?? 0) + 1;
        }
      }
      return counts;
    } catch (e) {
      throw MemberRepositoryException('Failed to count by plan: $e');
    }
  }
}

/// Domain-specific exception for Member operations.
class MemberRepositoryException implements Exception {
  final String message;
  const MemberRepositoryException(this.message);

  @override
  String toString() => 'MemberRepositoryException: $message';
}
