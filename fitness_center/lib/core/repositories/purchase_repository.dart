import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/purchase.dart';

/// Repository for Purchase data access.
class PurchaseRepository {
  final SupabaseClient _client;

  PurchaseRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  // ─── Read ───────────────────────────────────────────────────────

  /// Returns all purchases ordered by date (newest first).
  Future<List<Purchase>> getAll() async {
    try {
      final response = await _client
          .from('purchases')
          .select('*')
          .order('purchased_at', ascending: false);
      return (response as List)
          .map((json) => Purchase.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw PurchaseRepositoryException('Failed to fetch purchases: $e');
    }
  }

  /// Returns purchases for a specific member.
  Future<List<Purchase>> getByMember(String memberId) async {
    try {
      final response = await _client
          .from('purchases')
          .select('*')
          .eq('member_id', memberId)
          .order('purchased_at', ascending: false);
      return (response as List)
          .map((json) => Purchase.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw PurchaseRepositoryException('Failed to fetch member purchases: $e');
    }
  }

  /// Returns purchases for a specific branch.
  Future<List<Purchase>> getByBranch(String branchId) async {
    try {
      final response = await _client
          .from('purchases')
          .select('*')
          .eq('branch', branchId)
          .order('purchased_at', ascending: false);
      return (response as List)
          .map((json) => Purchase.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw PurchaseRepositoryException('Failed to fetch branch purchases: $e');
    }
  }

  /// Returns purchases within a date range.
  Future<List<Purchase>> getByDateRange(
      DateTime startDate, DateTime endDate) async {
    try {
      final response = await _client
          .from('purchases')
          .select('*')
          .gte('purchased_at', startDate.toIso8601String())
          .lte('purchased_at', endDate.toIso8601String())
          .order('purchased_at', ascending: false);
      return (response as List)
          .map((json) => Purchase.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw PurchaseRepositoryException(
          'Failed to fetch purchases by date range: $e');
    }
  }

  /// Returns a single purchase by ID.
  Future<Purchase?> getById(String id) async {
    try {
      final response = await _client
          .from('purchases')
          .select('*')
          .eq('id', id)
          .maybeSingle();
      if (response == null) return null;
      return Purchase.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw PurchaseRepositoryException('Failed to fetch purchase: $e');
    }
  }

  /// Returns the next barcode in format FCPXXXXXXXX.
  Future<String> generateNextBarcode() async {
    try {
      final response = await _client
          .from('purchases')
          .select('barcode')
          .like('barcode', 'FCP%')
          .order('barcode', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response != null && response['barcode'] != null) {
        try {
          final n = int.parse(response['barcode'].substring(3)) + 1;
          return 'FCP${n.toString().padLeft(8, '0')}';
        } catch (_) {
          return 'FCP00000001';
        }
      }
      return 'FCP00000001';
    } catch (e) {
      throw PurchaseRepositoryException('Failed to generate barcode: $e');
    }
  }

  // ─── Write ──────────────────────────────────────────────────────

  /// Creates a new purchase. Returns the created purchase.
  Future<Purchase> create(Purchase purchase) async {
    try {
      final response = await _client
          .from('purchases')
          .insert(purchase.toJson())
          .select()
          .single();
      return Purchase.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw PurchaseRepositoryException('Failed to create purchase: $e');
    }
  }

  /// Deletes a purchase by ID.
  Future<void> delete(String id) async {
    try {
      await _client.from('purchases').delete().eq('id', id);
    } catch (e) {
      throw PurchaseRepositoryException('Failed to delete purchase: $e');
    }
  }

  // ─── Aggregations ───────────────────────────────────────────────

  /// Returns total revenue across all purchases.
  Future<double> totalRevenue({String? branchId}) async {
    try {
      final purchases =
          branchId != null ? await getByBranch(branchId) : await getAll();
      return purchases.fold<double>(0, (sum, p) => sum + p.amount);
    } catch (e) {
      throw PurchaseRepositoryException('Failed to calculate revenue: $e');
    }
  }

  /// Returns revenue grouped by category.
  Future<Map<String, double>> revenueByCategory({String? branchId}) async {
    try {
      final purchases =
          branchId != null ? await getByBranch(branchId) : await getAll();
      final categories = <String, double>{};
      for (final p in purchases) {
        final cat = p.category.isEmpty ? 'Other' : p.category;
        categories[cat] = (categories[cat] ?? 0) + p.amount;
      }
      return categories;
    } catch (e) {
      throw PurchaseRepositoryException(
          'Failed to calculate revenue by category: $e');
    }
  }

  /// Returns daily revenue for the last N days.
  Future<Map<String, double>> dailyRevenue({int days = 7}) async {
    try {
      final now = DateTime.now();
      final startDate = now.subtract(Duration(days: days));
      final purchases = await getByDateRange(startDate, now);

      final daily = <String, double>{};
      for (int i = days - 1; i >= 0; i--) {
        final date = now.subtract(Duration(days: i));
        final key = '${date.day}/${date.month}';
        daily[key] = 0;
      }

      for (final p in purchases) {
        try {
          final date = DateTime.parse(p.purchasedAt);
          final key = '${date.day}/${date.month}';
          if (daily.containsKey(key)) {
            daily[key] = daily[key]! + p.amount;
          }
        } catch (_) {}
      }

      return daily;
    } catch (e) {
      throw PurchaseRepositoryException('Failed to calculate daily revenue: $e');
    }
  }
}

/// Domain-specific exception for Purchase operations.
class PurchaseRepositoryException implements Exception {
  final String message;
  const PurchaseRepositoryException(this.message);

  @override
  String toString() => 'PurchaseRepositoryException: $message';
}
