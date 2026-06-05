import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_center/core/utils/validators.dart';

void main() {
  group('Validators', () {
    group('required', () {
      test('returns null for non-empty value', () {
        expect(Validators.required('test'), isNull);
      });

      test('returns error for empty string', () {
        expect(Validators.required(''), equals('This field is required'));
      });

      test('returns error for null', () {
        expect(Validators.required(null), equals('This field is required'));
      });

      test('returns error for whitespace only', () {
        expect(Validators.required('   '), equals('This field is required'));
      });

      test('uses custom field name', () {
        expect(Validators.required('', 'Username'), equals('Username is required'));
      });
    });

    group('email', () {
      test('returns null for valid email', () {
        expect(Validators.email('test@example.com'), isNull);
      });

      test('returns error for invalid email', () {
        expect(Validators.email('invalid-email'), isNotNull);
      });

      test('returns error for empty email', () {
        expect(Validators.email(''), equals('Email is required'));
      });

      test('returns error for null', () {
        expect(Validators.email(null), equals('Email is required'));
      });

      test('accepts email with subdomain', () {
        expect(Validators.email('user@sub.domain.com'), isNull);
      });
    });

    group('phone', () {
      test('returns null for valid phone', () {
        expect(Validators.phone('1234567890'), isNull);
      });

      test('returns null for phone with country code', () {
        expect(Validators.phone('+1234567890'), isNull);
      });

      test('returns error for too short phone', () {
        expect(Validators.phone('123'), isNotNull);
      });

      test('returns error for empty phone', () {
        expect(Validators.phone(''), equals('Phone number is required'));
      });
    });

    group('password', () {
      test('returns null for strong password', () {
        expect(Validators.password('StrongPass1'), isNull);
      });

      test('returns error for short password', () {
        expect(Validators.password('Ab1'), isNotNull);
      });

      test('returns error for missing uppercase', () {
        expect(Validators.password('nouppercase1'), isNotNull);
      });

      test('returns error for missing lowercase', () {
        expect(Validators.password('NOLOWERCASE1'), isNotNull);
      });

      test('returns error for missing number', () {
        expect(Validators.password('NoNumberHere'), isNotNull);
      });

      test('returns error for empty password', () {
        expect(Validators.password(''), equals('Password is required'));
      });
    });

    group('confirmPassword', () {
      test('returns null when passwords match', () {
        expect(Validators.confirmPassword('password', 'password'), isNull);
      });

      test('returns error when passwords do not match', () {
        expect(
          Validators.confirmPassword('password1', 'password'),
          equals('Passwords do not match'),
        );
      });

      test('returns error for empty confirm password', () {
        expect(
          Validators.confirmPassword('', 'password'),
          equals('Please confirm your password'),
        );
      });
    });

    group('minLength', () {
      test('returns null for sufficient length', () {
        expect(Validators.minLength('test', 3), isNull);
      });

      test('returns error for insufficient length', () {
        expect(
          Validators.minLength('ab', 3),
          equals('This field must be at least 3 characters'),
        );
      });

      test('uses custom field name', () {
        expect(
          Validators.minLength('ab', 3, 'Username'),
          equals('Username must be at least 3 characters'),
        );
      });
    });

    group('maxLength', () {
      test('returns null for acceptable length', () {
        expect(Validators.maxLength('test', 10), isNull);
      });

      test('returns error for exceeding length', () {
        expect(
          Validators.maxLength('this is a long string', 5),
          equals('This field must be no more than 5 characters'),
        );
      });
    });

    group('numeric', () {
      test('returns null for valid number', () {
        expect(Validators.numeric('123'), isNull);
      });

      test('returns null for decimal number', () {
        expect(Validators.numeric('12.5'), isNull);
      });

      test('returns error for non-numeric string', () {
        expect(Validators.numeric('abc'), equals('This field must be a valid number'));
      });

      test('returns error for empty string', () {
        expect(Validators.numeric(''), equals('This field is required'));
      });
    });

    group('positiveNumber', () {
      test('returns null for positive number', () {
        expect(Validators.positiveNumber('100'), isNull);
      });

      test('returns error for zero', () {
        expect(
          Validators.positiveNumber('0'),
          equals('Amount must be greater than 0'),
        );
      });

      test('returns error for negative number', () {
        expect(
          Validators.positiveNumber('-5'),
          equals('Amount must be greater than 0'),
        );
      });

      test('returns error for non-numeric string', () {
        expect(
          Validators.positiveNumber('abc'),
          equals('Amount must be a valid number'),
        );
      });
    });

    group('combine', () {
      test('returns null when all validators pass', () {
        expect(
          Validators.combine([
            () => Validators.required('test'),
            () => Validators.minLength('test', 3),
          ]),
          isNull,
        );
      });

      test('returns first error encountered', () {
        expect(
          Validators.combine([
            () => Validators.required(''),
            () => Validators.minLength('test', 3),
          ]),
          equals('This field is required'),
        );
      });

      test('returns second error if first passes', () {
        expect(
          Validators.combine([
            () => Validators.required('test'),
            () => Validators.minLength('ab', 3),
          ]),
          equals('This field must be at least 3 characters'),
        );
      });
    });
  });
}
