import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

/// Repository for SubscriptionPlan data access.
class SubscriptionRepository {
  final SupabaseClient _client;

  SubscriptionRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  // ─── Read ───────────────────────────────────────────────────────

  /// Returns all active subscription plans.
  Future<List<SubscriptionPlan>> getAll() async {
    try {
      final response = await _client
          .from('subscriptions')
          .select('*')
          .eq('is_active', 1)
          .order('price', ascending: true);
      return (response as List)
          .map((json) => SubscriptionPlan.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw SubscriptionRepositoryException('Failed to fetch subscriptions: $e');
    }
  }

  /// Returns all subscription plans including inactive ones.
  Future<List<SubscriptionPlan>> getAllIncludingInactive() async {
    try {
      final response = await _client
          .from('subscriptions')
          .select('*')
          .order('price', ascending: true);
      return (response as List)
          .map((json) => SubscriptionPlan.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw SubscriptionRepositoryException('Failed to fetch subscriptions: $e');
    }
  }

  /// Returns a single subscription plan by ID.
  Future<SubscriptionPlan?> getById(String id) async {
    try {
      final response = await _client
          .from('subscriptions')
          .select('*')
          .eq('id', id)
          .maybeSingle();
      if (response == null) return null;
      return SubscriptionPlan.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw SubscriptionRepositoryException('Failed to fetch subscription: $e');
    }
  }

  /// Returns the active subscription plan for a member.
  Future<SubscriptionPlan?> getForMember(String memberId) async {
    try {
      final response = await _client
          .from('subscriptions')
          .select('*')
          .eq('is_active', 1)
          .order('price', ascending: true)
          .limit(1)
          .maybeSingle();
      if (response == null) return null;
      return SubscriptionPlan.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw SubscriptionRepositoryException(
          'Failed to fetch member subscription: $e');
    }
  }

  /// Returns subscription plan counts grouped by type.
  Future<Map<String, int>> countByType() async {
    try {
      final plans = await getAll();
      final counts = <String, int>{};
      for (final p in plans) {
        counts[p.type] = (counts[p.type] ?? 0) + 1;
      }
      return counts;
    } catch (e) {
      throw SubscriptionRepositoryException('Failed to count by type: $e');
    }
  }

  // ─── Write ──────────────────────────────────────────────────────

  /// Creates a new subscription plan. Returns the created plan.
  Future<SubscriptionPlan> create(SubscriptionPlan plan) async {
    try {
      final response = await _client
          .from('subscriptions')
          .insert(plan.toJson())
          .select()
          .single();
      return SubscriptionPlan.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw SubscriptionRepositoryException('Failed to create subscription: $e');
    }
  }

  /// Updates a subscription plan. Returns the updated plan.
  Future<SubscriptionPlan> update(SubscriptionPlan plan) async {
    try {
      final response = await _client
          .from('subscriptions')
          .update(plan.toJson())
          .eq('id', plan.id)
          .select()
          .single();
      return SubscriptionPlan.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw SubscriptionRepositoryException('Failed to update subscription: $e');
    }
  }

  /// Activates or deactivates a subscription plan.
  Future<SubscriptionPlan> setActive(String id, bool isActive) async {
    try {
      final response = await _client
          .from('subscriptions')
          .update({'is_active': isActive ? 1 : 0})
          .eq('id', id)
          .select()
          .single();
      return SubscriptionPlan.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw SubscriptionRepositoryException(
          'Failed to toggle subscription active state: $e');
    }
  }

  /// Deletes a subscription plan by ID.
  Future<void> delete(String id) async {
    try {
      await _client.from('subscriptions').delete().eq('id', id);
    } catch (e) {
      throw SubscriptionRepositoryException('Failed to delete subscription: $e');
    }
  }
}

/// Domain-specific exception for Subscription operations.
class SubscriptionRepositoryException implements Exception {
  final String message;
  const SubscriptionRepositoryException(this.message);

  @override
  String toString() => 'SubscriptionRepositoryException: $message';
}
