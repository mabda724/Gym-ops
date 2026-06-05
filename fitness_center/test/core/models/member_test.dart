import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_center/core/models/member.dart';

void main() {
  group('Member', () {
    test('creates member with required fields', () {
      final member = Member(
        id: '1',
        systemId: 'FC-000001',
        firstName: 'John',
        lastName: 'Doe',
      );

      expect(member.id, equals('1'));
      expect(member.systemId, equals('FC-000001'));
      expect(member.firstName, equals('John'));
      expect(member.lastName, equals('Doe'));
    });

    test('returns full name correctly', () {
      final member = Member(
        id: '1',
        systemId: 'FC-000001',
        firstName: 'John',
        lastName: 'Doe',
      );

      expect(member.fullName, equals('John Doe'));
    });

    test('returns initials correctly', () {
      final member = Member(
        id: '1',
        systemId: 'FC-000001',
        firstName: 'John',
        lastName: 'Doe',
      );

      expect(member.initials, equals('JD'));
    });

    test('handles single character names', () {
      final member = Member(
        id: '1',
        systemId: 'FC-000001',
        firstName: 'J',
        lastName: 'D',
      );

      expect(member.initials, equals('JD'));
    });

    test('creates member from JSON', () {
      final json = {
        'id': '1',
        'system_id': 'FC-000001',
        'first_name': 'John',
        'last_name': 'Doe',
        'email': 'john@example.com',
        'phone': '1234567890',
        'branch': 'Main',
        'subscription_plan': 'Premium',
        'status': 'active',
        'join_date': '2024-01-01',
        'last_visit': '2024-06-01',
        'notes': 'Test notes',
        'created_at': '2024-01-01T00:00:00',
        'training_category': 'Strength',
      };

      final member = Member.fromJson(json);

      expect(member.id, equals('1'));
      expect(member.email, equals('john@example.com'));
      expect(member.branch, equals('Main'));
      expect(member.status, equals('active'));
    });

    test('converts member to JSON', () {
      final member = Member(
        id: '1',
        systemId: 'FC-000001',
        firstName: 'John',
        lastName: 'Doe',
        email: 'john@example.com',
        phone: '1234567890',
        branch: 'Main',
        subscriptionPlan: 'Premium',
        status: 'active',
      );

      final json = member.toJson();

      expect(json['id'], equals('1'));
      expect(json['first_name'], equals('John'));
      expect(json['last_name'], equals('Doe'));
      expect(json['email'], equals('john@example.com'));
      expect(json['branch'], equals('Main'));
    });

    test('handles null values in JSON gracefully', () {
      final json = <String, dynamic>{
        'id': '1',
        'system_id': 'FC-000001',
        'first_name': 'John',
        'last_name': 'Doe',
      };

      final member = Member.fromJson(json);

      expect(member.email, equals(''));
      expect(member.phone, equals(''));
      expect(member.status, equals('active'));
    });

    test('defaults to active status', () {
      final member = Member(
        id: '1',
        systemId: 'FC-000001',
        firstName: 'John',
        lastName: 'Doe',
      );

      expect(member.status, equals('active'));
    });

    test('handles empty names for initials', () {
      final member = Member(
        id: '1',
        systemId: 'FC-000001',
        firstName: '',
        lastName: '',
      );

      expect(member.initials, equals(''));
    });
  });
}
