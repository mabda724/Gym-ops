import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/coach.dart';

/// Repository for Coach data access.
class CoachRepository {
  final SupabaseClient _client;

  CoachRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  // ─── Read ───────────────────────────────────────────────────────

  /// Returns all coaches ordered by name.
  Future<List<Coach>> getAll() async {
    try {
      final response = await _client
          .from('coaches')
          .select('*')
          .order('first_name', ascending: true);
      return (response as List)
          .map((json) => Coach.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CoachRepositoryException('Failed to fetch coaches: $e');
    }
  }

  /// Returns active coaches only.
  Future<List<Coach>> getActive() async {
    try {
      final response = await _client
          .from('coaches')
          .select('*')
          .eq('status', 'active')
          .order('first_name', ascending: true);
      return (response as List)
          .map((json) => Coach.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CoachRepositoryException('Failed to fetch active coaches: $e');
    }
  }

  /// Returns coaches for a specific branch.
  Future<List<Coach>> getByBranch(String branchId) async {
    try {
      final response = await _client
          .from('coaches')
          .select('*')
          .eq('branch', branchId)
          .order('first_name', ascending: true);
      return (response as List)
          .map((json) => Coach.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CoachRepositoryException('Failed to fetch coaches by branch: $e');
    }
  }

  /// Returns a single coach by ID.
  Future<Coach?> getById(String id) async {
    try {
      final response = await _client
          .from('coaches')
          .select('*')
          .eq('id', id)
          .maybeSingle();
      if (response == null) return null;
      return Coach.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw CoachRepositoryException('Failed to fetch coach: $e');
    }
  }

  /// Returns coach count.
  Future<int> count({String? branchId}) async {
    try {
      var query = _client.from('coaches').select('id');
      if (branchId != null) {
        query = query.eq('branch', branchId);
      }
      final response = await query;
      return (response as List).length;
    } catch (e) {
      throw CoachRepositoryException('Failed to count coaches: $e');
    }
  }

  /// Returns average coach rating.
  Future<double> averageRating() async {
    try {
      final coaches = await getAll();
      if (coaches.isEmpty) return 0.0;
      final total = coaches.fold<double>(0, (sum, c) => sum + c.rating);
      return total / coaches.length;
    } catch (e) {
      throw CoachRepositoryException('Failed to compute average rating: $e');
    }
  }

  /// Returns coaches matching a search query (name, specialization).
  Future<List<Coach>> search(String query) async {
    try {
      final response = await _client
          .from('coaches')
          .select('*')
          .or('first_name.ilike.%$query%,last_name.ilike.%$query%,specialization.ilike.%$query%')
          .order('first_name', ascending: true);
      return (response as List)
          .map((json) => Coach.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CoachRepositoryException('Failed to search coaches: $e');
    }
  }

  // ─── Write ──────────────────────────────────────────────────────

  /// Creates a new coach. Returns the created coach.
  Future<Coach> create(Coach coach) async {
    try {
      final data = coach.toJson();
      data['rating'] = 0;
      data['sessions_per_week'] = 0;
      data['client_count'] = 0;
      data['status'] = 'active';
      data['created_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('coaches')
          .insert(data)
          .select()
          .single();
      return Coach.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw CoachRepositoryException('Failed to create coach: $e');
    }
  }

  /// Updates a coach. Returns the updated coach.
  Future<Coach> update(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client
          .from('coaches')
          .update(data)
          .eq('id', id)
          .select()
          .single();
      return Coach.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw CoachRepositoryException('Failed to update coach: $e');
    }
  }

  /// Updates coach status (active/inactive/suspended).
  Future<Coach> updateStatus(String id, String status) async {
    return update(id, {'status': status});
  }

  /// Deletes a coach by ID.
  Future<void> delete(String id) async {
    try {
      await _client.from('coaches').delete().eq('id', id);
    } catch (e) {
      throw CoachRepositoryException('Failed to delete coach: $e');
    }
  }
}

/// Domain-specific exception for Coach operations.
class CoachRepositoryException implements Exception {
  final String message;
  const CoachRepositoryException(this.message);

  @override
  String toString() => 'CoachRepositoryException: $message';
}
