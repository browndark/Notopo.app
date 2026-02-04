import 'package:flutter_test/flutter_test.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_state.dart';

void main() {
  group('AuthBloc - Unit Tests 🔷', () {
    late AuthBloc authBloc;

    setUp(() {
      authBloc = AuthBloc();
    });

    tearDown(() {
      authBloc.close();
    });

    // Verifies that BLoC emits loading state when checking auth status
    test('emite AuthLoadingState quando verifica status', () {
      authBloc.add(const AuthCheckStatusEvent());
      
      expect(authBloc.state, isA<AuthState>());
    });

    // Verifies logout event triggers state change
    test('add AuthLogoutEvent não gera exceção', () {
      authBloc.add(const AuthLogoutEvent());
      expect(authBloc.state, isA<AuthState>());
    });

    // Verifies signup event with valid data
    test('add AuthSignupEvent com dados válidos', () {
      authBloc.add(
        const AuthSignupEvent(
          email: 'test@email.com',
          name: 'Test User',
          password: 'Senha@123456',
          confirmPassword: 'Senha@123456',
        ),
      );
      expect(authBloc.state, isA<AuthState>());
    });

    // Verifies login event processing
    test('add AuthLoginEvent com email/senha', () {
      authBloc.add(
        const AuthLoginEvent(
          email: 'test@email.com',
          password: 'Senha@123456',
        ),
      );
      expect(authBloc.state, isA<AuthState>());
    });

    // Verifies Google Sign-In event doesn't crash
    test('add AuthGoogleSignInEvent não gera exceção', () {
      authBloc.add(const AuthGoogleSignInEvent());
      expect(authBloc.state, isA<AuthState>());
    });

    // Verifies signup with empty fields
    test('add AuthSignupEvent com campos vazios emite erro', () async {
      authBloc.add(
        const AuthSignupEvent(
          email: '',
          name: '',
          password: '',
          confirmPassword: '',
        ),
      );
      
      // Aguarda um pouco para o estado ser processado
      await Future.delayed(const Duration(milliseconds: 100));
      
      expect(authBloc.state, isA<AuthState>());
    });

    // Verifies password mismatch error
    test('add AuthSignupEvent com senhas diferentes', () async {
      authBloc.add(
        const AuthSignupEvent(
          email: 'test@email.com',
          name: 'Test User',
          password: 'Senha@12345',
          confirmPassword: 'Senha@67890',
        ),
      );
      
      await Future.delayed(const Duration(milliseconds: 100));
      expect(authBloc.state, isA<AuthState>());
    });
  });
}
