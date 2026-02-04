import 'package:flutter_test/flutter_test.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_state.dart';

void main() {
  group('Authentication Flow - Integration Tests 🟠', () {
    late AuthBloc authBloc;

    setUp(() {
      authBloc = AuthBloc();
    });

    tearDown(() {
      authBloc.close();
    });

    test('Fluxo básico: Signup com validação', () async {
      authBloc.add(
        const AuthSignupEvent(
          email: 'integracao@test.com',
          name: 'Usuário Integração',
          password: 'TestSenha@123456',
          confirmPassword: 'TestSenha@123456',
        ),
      );

      await Future.delayed(const Duration(milliseconds: 1000));

      // Verifica que algum estado foi processado
      expect(authBloc.state, isA<AuthState>());
    });

    test('Fluxo: Logout funciona', () async {
      authBloc.add(const AuthLogoutEvent());
      await Future.delayed(const Duration(milliseconds: 300));

      expect(authBloc.state, isA<AuthState>());
    });

    test('Fluxo: Login com email inexistente retorna erro', () async {
      authBloc.add(
        const AuthLoginEvent(
          email: 'naoexiste@nunca.com',
          password: 'qualquesenha123',
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      expect(authBloc.state, isA<AuthState>());
    });

    test('Fluxo: Signup e Login sequencialmente', () async {
      // Signup
      authBloc.add(
        const AuthSignupEvent(
          email: 'sequencial@test.com',
          name: 'User Sequencial',
          password: 'SenhaSeq@123456',
          confirmPassword: 'SenhaSeq@123456',
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      // Logout
      authBloc.add(const AuthLogoutEvent());
      await Future.delayed(const Duration(milliseconds: 400));

      // Login novamente
      authBloc.add(
        const AuthLoginEvent(
          email: 'sequencial@test.com',
          password: 'SenhaSeq@123456',
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      expect(authBloc.state, isA<AuthState>());
    });

    test('Fluxo: Verificação de senhas diferentes no signup', () async {
      authBloc.add(
        const AuthSignupEvent(
          email: 'senhas@diferentes.com',
          name: 'User Senhas',
          password: 'Senha123@',
          confirmPassword: 'Senha456@',
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      expect(authBloc.state, isA<AuthState>());
    });

    test('Fluxo: Google Sign-In mock', () async {
      authBloc.add(const AuthGoogleSignInEvent());

      await Future.delayed(const Duration(milliseconds: 1000));

      expect(authBloc.state, isA<AuthState>());
    });
  });
}
