import 'package:flutter_test/flutter_test.dart';
import 'package:no_topo/src/core/utils/auth_validators.dart';

void main() {
  group('AuthValidators - Unit Tests 🔷', () {
    
    group('validateEmail', () {
      test('retorna null para email válido', () {
        expect(
          AuthValidators.validateEmail('bruno@email.com'),
          isNull,
        );
      });

      test('retorna erro para email sem @', () {
        expect(
          AuthValidators.validateEmail('brunoemail.com'),
          isNotNull,
        );
      });

      test('retorna erro para email vazio', () {
        expect(
          AuthValidators.validateEmail(''),
          isNotNull,
        );
      });

      test('retorna erro para email muito longo', () {
        final longEmail = '${'a' * 250}@email.com';
        expect(
          AuthValidators.validateEmail(longEmail),
          isNotNull,
        );
      });
    });

    group('validatePassword', () {
      test('retorna null para senha válida (8+ chars)', () {
        expect(
          AuthValidators.validatePassword('senha@123'),
          isNull,
        );
      });

      test('retorna erro para senha muito curta (< 8)', () {
        expect(
          AuthValidators.validatePassword('pass'),
          isNotNull,
        );
      });

      test('retorna erro para senha muito longa (> 128)', () {
        final longPassword = 'a' * 129;
        expect(
          AuthValidators.validatePassword(longPassword),
          isNotNull,
        );
      });

      test('retorna null para senha com caracteres especiais', () {
        expect(
          AuthValidators.validatePassword('P@ssw0rd!#123'),
          isNull,
        );
      });
    });

    group('validateName', () {
      test('retorna null para nome válido', () {
        expect(
          AuthValidators.validateName('Bruno Silva'),
          isNull,
        );
      });

      test('retorna erro para nome muito curto (< 3)', () {
        expect(
          AuthValidators.validateName('Jo'),
          isNotNull,
        );
      });

      test('retorna erro para nome vazio', () {
        expect(
          AuthValidators.validateName(''),
          isNotNull,
        );
      });

      test('retorna erro para nome com números', () {
        expect(
          AuthValidators.validateName('Bruno Silva 123'),
          isNotNull, // Números não são permitidos
        );
      });
    });

    group('sanitizeEmail', () {
      test('remove espaços e converte para lowercase', () {
        expect(
          AuthValidators.sanitizeEmail('  Bruno@EMAIL.COM  '),
          'bruno@email.com',
        );
      });

      test('mantém email sem alterações se já limpo', () {
        expect(
          AuthValidators.sanitizeEmail('bruno@email.com'),
          'bruno@email.com',
        );
      });
    });

    group('sanitizeName', () {
      test('remove espaços mas não capitaliza', () {
        expect(
          AuthValidators.sanitizeName('  bruno silva  '),
          'bruno silva',
        );
      });

      test('mantém nome como está após trim', () {
        expect(
          AuthValidators.sanitizeName('João Paulo Nunes'),
          'João Paulo Nunes',
        );
      });
    });

    group('getPasswordStrength', () {
      test('retorna inteiro para senha fraca', () {
        final strength = AuthValidators.getPasswordStrength('123456');
        expect(strength, isA<int>());
        expect(strength, greaterThanOrEqualTo(0));
      });

      test('retorna inteiro para senha com 8+ chars', () {
        final strength = AuthValidators.getPasswordStrength('password');
        expect(strength, isA<int>());
        expect(strength, greaterThanOrEqualTo(0));
      });

      test('retorna inteiro para senha com maiúscula e número', () {
        final strength = AuthValidators.getPasswordStrength('Password123');
        expect(strength, isA<int>());
        expect(strength, greaterThanOrEqualTo(0));
      });

      test('retorna inteiro para senha muito forte', () {
        final strength = AuthValidators.getPasswordStrength('VeryStr0ng@Pass#123');
        expect(strength, isA<int>());
        expect(strength, greaterThanOrEqualTo(0));
      });
    });
  });
}
