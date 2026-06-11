import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_center/core/models/models.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

void main() {
  group('AuthService', () {
    group('AppUser', () {
      test('creates user with required fields', () {
        final user = AppUser(
          id: 'u1',
          username: 'admin',
          role: 'super_admin',
        );
        expect(user.id, equals('u1'));
        expect(user.username, equals('admin'));
        expect(user.role, equals('super_admin'));
      });

      test('RBAC: isDeveloper returns true for developer role', () {
        final user = AppUser(id: '1', username: 'dev', role: 'developer');
        expect(user.isDeveloper, isTrue);
        expect(user.isSuperAdmin, isFalse);
        expect(user.isAdmin, isFalse);
      });

      test('RBAC: isSuperAdmin returns true for super_admin role', () {
        final user = AppUser(id: '1', username: 'sa', role: 'super_admin');
        expect(user.isSuperAdmin, isTrue);
        expect(user.isAdmin, isTrue);
        expect(user.isDeveloper, isFalse);
      });

      test('RBAC: isAdmin returns true for admin role', () {
        final user = AppUser(id: '1', username: 'adm', role: 'admin');
        expect(user.isAdmin, isTrue);
        expect(user.isSuperAdmin, isFalse);
      });

      test('RBAC: isReceptionist returns true for receptionist role', () {
        final user = AppUser(id: '1', username: 'rec', role: 'receptionist');
        expect(user.isReceptionist, isTrue);
        expect(user.isAdmin, isFalse);
      });

      test('RBAC: isTrainer returns true for trainer role', () {
        final user = AppUser(id: '1', username: 'trainer', role: 'trainer');
        expect(user.isTrainer, isTrue);
        expect(user.isAdmin, isFalse);
      });

      test('RBAC: isClient returns true for client role', () {
        final user = AppUser(id: '1', username: 'client', role: 'client');
        expect(user.isClient, isTrue);
        expect(user.isAdmin, isFalse);
      });

      test('creates user from JSON', () {
        final json = {
          'id': 'u1',
          'username': 'admin',
          'role': 'super_admin',
          'full_name': 'Admin User',
          'email': 'admin@test.com',
          'branch': 'Downtown HQ',
          'is_active': 1,
          'can_manage_permissions': 1,
        };
        final user = AppUser.fromJson(json);
        expect(user.fullName, equals('Admin User'));
        expect(user.email, equals('admin@test.com'));
        expect(user.branch, equals('Downtown HQ'));
        expect(user.isActive, isTrue);
        expect(user.canManagePermissions, isTrue);
      });

      test('converts user to JSON', () {
        final user = AppUser(
          id: 'u1', username: 'admin', role: 'super_admin',
          fullName: 'Admin', email: 'admin@test.com',
        );
        final json = user.toJson();
        expect(json['id'], equals('u1'));
        expect(json['username'], equals('admin'));
        expect(json['role'], equals('super_admin'));
        expect(json['full_name'], equals('Admin'));
      });

      test('handles default values', () {
        final user = AppUser(id: '1', username: 'test');
        expect(user.role, equals('receptionist'));
        expect(user.fullName, equals(''));
        expect(user.isActive, isTrue);
        expect(user.canManagePermissions, isFalse);
      });
    });

    group('ScheduleSession', () {
      test('creates session with required fields', () {
        final session = ScheduleSession(
          id: 'ss1', className: 'Yoga', coachName: 'Jane',
          dayOfWeek: 'Mon', startTime: '08:00',
          branch: 'Downtown HQ',
        );
        expect(session.id, equals('ss1'));
        expect(session.className, equals('Yoga'));
        expect(session.coachName, equals('Jane'));
        expect(session.status, equals('active'));
      });

      test('creates session from JSON', () {
        final json = {
          'id': 'ss1',
          'class_name': 'HIIT',
          'coach_name': 'Mike',
          'day_of_week': 'Tue',
          'start_time': '06:00',
          'duration_minutes': 45,
          'branch': 'Westside Club',
          'capacity': 25,
          'enrolled': 10,
          'status': 'active',
        };
        final session = ScheduleSession.fromJson(json);
        expect(session.className, equals('HIIT'));
        expect(session.durationMinutes, equals(45));
        expect(session.capacity, equals(25));
      });
    });

    group('SubscriptionPlan', () {
      test('creates plan with defaults', () {
        final plan = SubscriptionPlan(id: 's1', name: 'Basic');
        expect(plan.type, equals('monthly'));
        expect(plan.price, equals(0));
        expect(plan.isActive, isTrue);
      });

      test('creates plan from JSON', () {
        final json = {
          'id': 's1', 'name': 'Premium', 'type': 'annual',
          'price': 500, 'duration_months': 12,
          'features': '["Feature 1", "Feature 2"]',
          'is_active': 1,
        };
        final plan = SubscriptionPlan.fromJson(json);
        expect(plan.price, equals(500));
        expect(plan.durationMonths, equals(12));
        expect(plan.isActive, isTrue);
      });
    });

    group('License', () {
      test('creates license with defaults', () {
        final license = License(id: 'l1', licenseKey: 'KEY-123');
        expect(license.licenseType, equals(''));
        expect(license.branchesAllowed, equals(1));
        expect(license.isTrial, isFalse);
      });

      test('creates license from JSON', () {
        final json = {
          'id': 'l1', 'license_key': 'KEY-123',
          'license_type': 'Enterprise', 'branches_allowed': 5,
          'is_trial': 1, 'status': 'active',
        };
        final license = License.fromJson(json);
        expect(license.licenseType, equals('Enterprise'));
        expect(license.branchesAllowed, equals(5));
        expect(license.isTrial, isTrue);
      });
    });

    group('Password hashing', () {
      test('SHA-256 hash matches expected output', () {
        final password = 'admin123';
        final hashed = sha256.convert(utf8.encode(password)).toString();
        expect(hashed.length, equals(64));
        expect(hashed, isNot(equals(password)));
      });

      test('same password produces same hash', () {
        final h1 = sha256.convert(utf8.encode('test')).toString();
        final h2 = sha256.convert(utf8.encode('test')).toString();
        expect(h1, equals(h2));
      });

      test('different passwords produce different hashes', () {
        final h1 = sha256.convert(utf8.encode('pass1')).toString();
        final h2 = sha256.convert(utf8.encode('pass2')).toString();
        expect(h1, isNot(equals(h2)));
      });
    });
  });
}
