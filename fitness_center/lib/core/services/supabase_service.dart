import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'dart:math';
import '../models/models.dart';
import '../models/member.dart';
import '../models/purchase.dart';
import '../models/coach.dart';
import 'auth_service.dart';

class SupabaseService {
  late final SupabaseClient _client;
  final _uuid = const Uuid();

  SupabaseService() {
    _client = Supabase.instance.client;
  }

  // Auth - delegates to AuthService
  Future<AppUser?> auth(String username, String password) async {
    return await authService.login(username, password);
  }

  Future<void> audit(String userId, String action, [String details = '']) async {
    await _client.from('audit_log').insert({
      'id': _uuid.v4(),
      'user_id': userId,
      'action': action,
      'details': details,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // Generic CRUD
  /// Queries a table with optional where clause.
  /// Supports simple equality patterns: "field='value'" or "field=value" (for booleans/numbers).
  Future<List<Map<String, dynamic>>> all(String table, {String? where}) async {
    var query = _client.from(table).select('*');
    if (where != null && where.isNotEmpty) {
      // Handle string equality: "field='value'"
      final eqMatch = RegExp(r"(\w+)\s*=\s*'([^']+)'").firstMatch(where);
      if (eqMatch != null) {
        query = query.eq(eqMatch.group(1)!, eqMatch.group(2)!);
      } else {
        // Handle boolean/numeric equality: "field=value"
        final rawMatch = RegExp(r"(\w+)\s*=\s*(\w+)").firstMatch(where);
        if (rawMatch != null) {
          final field = rawMatch.group(1)!;
          final rawValue = rawMatch.group(2)!;
          final value = rawValue.toLowerCase() == 'true'
              ? true
              : rawValue.toLowerCase() == 'false'
                  ? false
                  : num.tryParse(rawValue) ?? rawValue;
          query = query.eq(field, value);
        }
      }
    }
    final response = await query;
    return List<Map<String, dynamic>>.from(response);
  }

  Future<int> count(String table, {String? where}) async {
    var query = _client.from(table).select('*');
    if (where != null && where.isNotEmpty) {
      final eqMatch = RegExp(r"(\w+)\s*=\s*'([^']+)'").firstMatch(where);
      if (eqMatch != null) {
        query = query.eq(eqMatch.group(1)!, eqMatch.group(2)!);
      } else {
        final rawMatch = RegExp(r"(\w+)\s*=\s*(\w+)").firstMatch(where);
        if (rawMatch != null) {
          final field = rawMatch.group(1)!;
          final rawValue = rawMatch.group(2)!;
          final value = rawValue.toLowerCase() == 'true'
              ? true
              : rawValue.toLowerCase() == 'false'
                  ? false
                  : num.tryParse(rawValue) ?? rawValue;
          query = query.eq(field, value);
        }
      }
    }
    final response = await query;
    return (response as List).length;
  }

  Future<void> add(String table, Map<String, dynamic> data) async {
    await _client.from(table).insert(data);
  }

  Future<void> upd(String table, Map<String, dynamic> data, String id) async {
    await _client.from(table).update(data).eq('id', id);
  }

  Future<void> rm(String table, String id) async {
    await _client.from(table).delete().eq('id', id);
  }

  // Members
  Future<List<Member>> allMembers() async {
    final response = await _client.from('members').select('*');
    return (response as List).map((j) => Member.fromJson(j)).toList();
  }

  Future<String> nextMemberId() async {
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
  }

  // Purchases
  Future<List<Purchase>> allPurchases() async {
    final response = await _client.from('purchases').select('*');
    return (response as List).map((j) => Purchase.fromJson(j)).toList();
  }

  Future<String> nextPurchaseBarcode() async {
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
  }

  // Coaches
  Future<List<Coach>> allCoaches() async {
    final response = await _client.from('coaches').select('*');
    return (response as List).map((j) => Coach.fromJson(j)).toList();
  }

  // Subscriptions
  Future<List<SubscriptionPlan>> allSubscriptions() async {
    final response = await _client
        .from('subscriptions')
        .select('*')
        .eq('is_active', 1);
    return (response as List).map((j) => SubscriptionPlan.fromJson(j)).toList();
  }

  // Licenses
  Future<License?> activeLicense() async {
    final response = await _client
        .from('licenses')
        .select('*')
        .eq('status', 'active')
        .order('expires_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return response != null ? License.fromJson(response) : null;
  }

  Future<List<License>> allLicenses() async {
    final response = await _client.from('licenses').select('*');
    return (response as List).map((j) => License.fromJson(j)).toList();
  }

  // Users
  Future<List<AppUser>> allUsers() async {
    final response = await _client.from('admin_users').select('*');
    return (response as List).map((j) => AppUser.fromJson(j)).toList();
  }

  // Email
  Future<EmailConfig?> getEmailConfig() async {
    final response = await _client.from('email_config').select('*').limit(1).maybeSingle();
    return response != null ? EmailConfig.fromJson(response) : null;
  }

  Future<void> saveEmailConfig(Map<String, dynamic> data) async {
    final existing = await _client.from('email_config').select('id').limit(1).maybeSingle();
    if (existing != null) {
      await _client.from('email_config').update(data).eq('id', existing['id']);
    } else {
      data['id'] = _uuid.v4();
      data['created_at'] = DateTime.now().toIso8601String();
      await _client.from('email_config').insert(data);
    }
  }

  Future<List<Map<String, dynamic>>> allEmailRecipients() async {
    final response = await _client.from('email_recipients').select('*');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> allEmailSchedules() async {
    final response = await _client.from('email_schedules').select('*');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> allEmailLog() async {
    final response = await _client.from('email_log').select('*');
    return List<Map<String, dynamic>>.from(response);
  }

  // Config
  Future<String> getConfig(String key) async {
    final response = await _client
        .from('app_config')
        .select('value')
        .eq('key', key)
        .maybeSingle();
    return response?['value'] ?? '';
  }

  Future<void> setConfig(String key, String value) async {
    final existing = await _client
        .from('app_config')
        .select('key')
        .eq('key', key)
        .maybeSingle();
    if (existing != null) {
      await _client.from('app_config').update({'value': value}).eq('key', key);
    } else {
      await _client.from('app_config').insert({'key': key, 'value': value});
    }
  }

  // Audit log
  Future<List<AuditLog>> allAuditLogs() async {
    final response = await _client.from('audit_log').select('*');
    return (response as List).map((j) => AuditLog.fromJson(j)).toList();
  }

  // Roles
  Future<List<Map<String, dynamic>>> allRoles() async {
    final response = await _client.from('roles').select('*');
    return List<Map<String, dynamic>>.from(response);
  }

  // Training categories
  Future<List<Map<String, dynamic>>> allTrainingCategories() async {
    final response = await _client.from('training_categories').select('*').eq('is_active', 1);
    return List<Map<String, dynamic>>.from(response);
  }

  // Upsell services
  Future<List<Map<String, dynamic>>> allUpsellServices() async {
    final response = await _client.from('upsell_services').select('*').eq('is_active', 1);
    return List<Map<String, dynamic>>.from(response);
  }

  // Lookup
  Future<Map<String, dynamic>?> lookupCode(String code) async {
    code = code.trim();
    if (code.startsWith('FCP')) {
      final response = await _client
          .from('purchases')
          .select('*')
          .eq('barcode', code)
          .maybeSingle();
      if (response != null) return {'type': 'purchase', 'data': Purchase.fromJson(response)};
    }
    final memberResponse = await _client
        .from('members')
        .select('*')
        .eq('system_id', code)
        .maybeSingle();
    if (memberResponse != null) return {'type': 'member', 'data': Member.fromJson(memberResponse)};
    return null;
  }

  String genKey() {
    final rng = Random();
    return 'FC-${List.generate(3, (_) => rng.nextInt(0xFFFFFFFF).toRadixString(16).toUpperCase().padLeft(8, '0')).join('-')}';
  }

  // Payments
  Future<List<Map<String, dynamic>>> allPayments({String? purchaseId}) async {
    var q = _client.from('payments').select('*');
    if (purchaseId != null) q = q.eq('purchase_id', purchaseId);
    final r = await q;
    return List<Map<String, dynamic>>.from(r);
  }

  // Upsell services CRUD
  Future<void> addUpsellService(Map<String, dynamic> data) async {
    data['id'] = _uuid.v4();
    data['is_active'] = 1;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('upsell_services').insert(data);
  }

  Future<void> removeUpsellService(String id) async {
    await _client.from('upsell_services').delete().eq('id', id);
  }

  // Email recipients CRUD
  Future<void> addEmailRecipient(Map<String, dynamic> data) async {
    data['id'] = _uuid.v4();
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('email_recipients').insert(data);
  }

  Future<void> removeEmailRecipient(String id) async {
    await _client.from('email_recipients').delete().eq('id', id);
  }

  // Email schedules CRUD
  Future<void> addEmailSchedule(Map<String, dynamic> data) async {
    data['id'] = _uuid.v4();
    data['is_active'] = 1;
    data['last_sent'] = '';
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('email_schedules').insert(data);
  }

  Future<void> updateEmailSchedule(String id, Map<String, dynamic> data) async {
    await _client.from('email_schedules').update(data).eq('id', id);
  }

  // Email log
  Future<void> addEmailLog(Map<String, dynamic> data) async {
    data['id'] = _uuid.v4();
    await _client.from('email_log').insert(data);
  }

  // Licenses CRUD
  Future<void> createLicense(Map<String, dynamic> data) async {
    data['id'] = _uuid.v4();
    await _client.from('licenses').insert(data);
  }

  Future<void> updateLicense(String id, Map<String, dynamic> data) async {
    await _client.from('licenses').update(data).eq('id', id);
  }

  // Admin users CRUD
  Future<void> createUser(Map<String, dynamic> data) async {
    data['id'] = _uuid.v4();
    data['is_active'] = 1;
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('admin_users').insert(data);
  }

  // Coaches CRUD
  Future<void> addCoach(Map<String, dynamic> data) async {
    data['id'] = _uuid.v4();
    data['rating'] = 0;
    data['sessions_per_week'] = 0;
    data['client_count'] = 0;
    data['status'] = 'active';
    data['created_at'] = DateTime.now().toIso8601String();
    await _client.from('coaches').insert(data);
  }

  Future<void> updateCoach(String id, Map<String, dynamic> data) async {
    await _client.from('coaches').update(data).eq('id', id);
  }

  // Member methods
  Future<void> updateMember(String id, Map<String, dynamic> data) async {
    await _client.from('members').update(data).eq('id', id);
  }

  // Admin user methods
  Future<void> updateUser(String id, Map<String, dynamic> data) async {
    await _client.from('admin_users').update(data).eq('id', id);
  }

  // Schedule CRUD
  Future<List<ScheduleSession>> allScheduleSessions() async {
    try {
      final response = await _client.from('schedule_sessions').select('*');
      return (response as List).map((j) => ScheduleSession.fromJson(j)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addScheduleSession(Map<String, dynamic> data) async {
    data['id'] = _uuid.v4();
    data['status'] = 'active';
    await _client.from('schedule_sessions').insert(data);
  }

  Future<void> updateScheduleSession(String id, Map<String, dynamic> data) async {
    await _client.from('schedule_sessions').update(data).eq('id', id);
  }

  Future<void> deleteScheduleSession(String id) async {
    await _client.from('schedule_sessions').delete().eq('id', id);
  }

  // Analytics stats
  Future<Map<String, dynamic>> getAnalyticsStats() async {
    final members = await allMembers();
    final purchases = await allPurchases();
    final coaches = await allCoaches();

    final active = members.where((m) => m.status == 'active').length;
    final totalRevenue = purchases.fold<double>(0, (s, p) => s + p.amount);
    final avgRating = coaches.isEmpty ? 0.0 : coaches.fold<double>(0, (s, c) => s + c.rating) / coaches.length;

    // Segment by plan
    final premium = members.where((m) => m.subscriptionPlan == 'Premium').length;
    final standard = members.where((m) => m.subscriptionPlan == 'Standard').length;
    final casual = members.where((m) => m.subscriptionPlan == 'Casual').length;
    final inactive = members.where((m) => m.status == 'inactive' || m.status == 'expired' || m.status == 'frozen').length;

    // Branch distribution
    final branchCounts = <String, int>{};
    for (final m in members) {
      branchCounts[m.branch] = (branchCounts[m.branch] ?? 0) + 1;
    }

    // Category distribution
    final catCounts = <String, int>{};
    for (final m in members) {
      if (m.trainingCategory.isNotEmpty) {
        for (final cat in m.trainingCategory.split(', ')) {
          if (cat.isNotEmpty) catCounts[cat] = (catCounts[cat] ?? 0) + 1;
        }
      }
    }

    // Top spenders (purchases by member)
    final spendByMember = <String, double>{};
    for (final p in purchases) {
      if (p.memberName.isNotEmpty && p.memberName != 'Walk-in') {
        spendByMember[p.memberName] = (spendByMember[p.memberName] ?? 0) + p.amount;
      }
    }

    return {
      'totalMembers': members.length,
      'activeMembers': active,
      'inactiveMembers': inactive,
      'totalRevenue': totalRevenue,
      'totalPurchases': purchases.length,
      'totalCoaches': coaches.length,
      'avgRating': avgRating,
      'premium': premium,
      'standard': standard,
      'casual': casual,
      'branchCounts': branchCounts,
      'catCounts': catCounts,
      'spendByMember': spendByMember,
    };
  }

  // Database size (for web, approximate from row counts)
  Future<Map<String, int>> getTableCounts() async {
    final tables = ['members', 'purchases', 'coaches', 'admin_users', 'audit_log'];
    final counts = <String, int>{};
    for (final t in tables) {
      try {
        final r = await _client.from(t).select('id');
        counts[t] = (r as List).length;
      } catch (_) {
        counts[t] = 0;
      }
    }
    return counts;
  }
}
