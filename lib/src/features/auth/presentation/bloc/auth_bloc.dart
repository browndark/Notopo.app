import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import 'package:no_topo/src/core/services/storage_service.dart';
import '../../domain/entities/user.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthInitialState()) {
    on<AuthCheckStatusEvent>(_onCheckStatus);
    on<AuthLoginEvent>(_onLogin);
    on<AuthSignupEvent>(_onSignup);
    on<AuthLogoutEvent>(_onLogout);
    on<AuthGoogleSignInEvent>(_onGoogleSignIn);
    on<AuthSendVerificationEmailEvent>(_onSendVerificationEmail);
    on<AuthCheckEmailVerifiedEvent>(_onCheckEmailVerified);
    on<AuthResendVerificationEmailEvent>(_onResendVerificationEmail);
  }

  bool get _isFirebaseAvailable => Firebase.apps.isNotEmpty;
  fb.FirebaseAuth get _firebaseAuth => fb.FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Future<void> _onCheckStatus(
    AuthCheckStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Garantir que Firebase está pronto
      // Firebase check
      
      // Verificar Firebase Auth primeiro
      if (_isFirebaseAvailable) {
        final fbUser = _firebaseAuth.currentUser;
        if (fbUser != null) {
          debugPrint('✅ Usuário Firebase Auth encontrado: ${fbUser.email}');
          
          // Buscar dados do usuário no Firestore
          String userName = '';
          String? bio;
          String? avatarId;
          String? snapText;
          DateTime? snapExpiresAt;
          DateTime createdAt = DateTime.now();
          
          try {
            final userDoc = await _firestore.collection('users').doc(fbUser.uid).get();
            if (userDoc.exists) {
              debugPrint('✅ Documento Firestore encontrado');
              final userData = userDoc.data()!;
              userName = userData['name'] ?? '';
              bio = userData['bio'] as String?;
              avatarId = userData['avatarId'] as String?;
              snapText = userData['snapText'] as String?;
              snapExpiresAt = (userData['snapExpiresAt'] as Timestamp?)?.toDate();
              createdAt = (userData['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
            } else {
              debugPrint('⚠️ Documento Firestore não existe, criando...');
              // Gerar nome a partir do email ou displayName
              final generatedName = fbUser.displayName ?? 
                  (fbUser.email?.split('@').first ?? 'Usuário');
              userName = generatedName;
              
              // Criar documento se não existir
              await _firestore.collection('users').doc(fbUser.uid).set({
                'email': fbUser.email ?? '',
                'name': generatedName,
                'createdAt': FieldValue.serverTimestamp(),
                'emailVerified': fbUser.emailVerified,
                'followers': 0,
                'following': 0,
                'favorites': 0,
                'rankingsCount': 0,
                'bio': '',
                'photoUrl': '',
              });
            }
          } catch (e) {
            debugPrint('⚠️ Erro ao buscar/criar documento Firestore: $e');
          }
          
          // Manter usuário logado mesmo sem documento Firestore
          emit(AuthAuthenticatedState(user: User(
            id: fbUser.uid,
            email: fbUser.email ?? '',
            name: userName.isNotEmpty ? userName : (fbUser.displayName ?? ''),
            bio: bio,
            avatarId: avatarId,
            snapText: snapText,
            snapExpiresAt: snapExpiresAt,
            createdAt: createdAt,
          )));
          return;
        }
      }
      
      // Fallback: verificar storage local
      final user = await StorageService.getUser();
      if (user != null) {
        emit(AuthAuthenticatedState(user: _mapToUser(user)));
      } else {
        emit(const AuthUnauthenticatedState());
      }
    } catch (e) {
      emit(const AuthUnauthenticatedState());
    }
  }

  Future<void> _onLogin(
    AuthLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    try {
      final email = event.email.trim().toLowerCase();
      final password = event.password;

      if (email.isEmpty || password.isEmpty) {
        emit(const AuthErrorState(message: 'Email e senha são obrigatórios'));
        return;
      }
      
      // Garantir Firebase está pronto
      // Firebase check
      
      // Tentar login com Firebase Auth
      if (_isFirebaseAvailable) {
        try {
          debugPrint('🔐 Login: $email');
          
          final credential = await _firebaseAuth.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
          
          if (credential.user != null) {
            // Buscar dados do usuário no Firestore
            final userDoc = await _firestore.collection('users').doc(credential.user!.uid).get();
            String userName = '';
            String? bio;
            String? avatarId;
            String? snapText;
            DateTime? snapExpiresAt;
            
            if (userDoc.exists) {
              debugPrint('✅ Documento do usuário encontrado');
              final userData = userDoc.data()!;
              userName = userData['name'] ?? '';
              bio = userData['bio'] as String?;
              avatarId = userData['avatarId'] as String?;
              snapText = userData['snapText'] as String?;
              snapExpiresAt = (userData['snapExpiresAt'] as Timestamp?)?.toDate();
            } else {
              debugPrint('⚠️ Documento do usuário NÃO encontrado no Firestore');
            }
            
            debugPrint('✅ Login Firebase bem sucedido: ${credential.user!.email}');
            emit(AuthAuthenticatedState(user: User(
              id: credential.user!.uid,
              email: credential.user!.email ?? email,
              name: userName,
              bio: bio,
              avatarId: avatarId,
              snapText: snapText,
              snapExpiresAt: snapExpiresAt,
              createdAt: DateTime.now(),
            )));
            return;
          }
        } on fb.FirebaseAuthException catch (e) {
          debugPrint('❌ FirebaseAuthException no login: ${e.code} - ${e.message}');
          String message = 'Erro ao fazer login';
          if (e.code == 'user-not-found') {
            message = 'Email não cadastrado. Crie uma conta primeiro!';
          } else if (e.code == 'wrong-password') {
            message = 'Senha incorreta';
          } else if (e.code == 'invalid-email') {
            message = 'Email inválido';
          } else if (e.code == 'user-disabled') {
            message = 'Conta desativada';
          } else if (e.code == 'invalid-credential') {
            // Firebase retorna invalid-credential tanto para email inexistente quanto senha errada
            // Verificar se o email existe no Firestore
            try {
              final usersQuery = await _firestore
                  .collection('users')
                  .where('email', isEqualTo: email.toLowerCase().trim())
                  .limit(1)
                  .get();
              
              if (usersQuery.docs.isEmpty) {
                message = 'Email não cadastrado. Crie uma conta primeiro!';
              } else {
                message = 'Senha incorreta';
              }
            } catch (_) {
              message = 'Email ou senha incorretos';
            }
          }
          emit(AuthErrorState(message: message));
          return;
        } catch (e) {
          debugPrint('❌ Erro inesperado no login: $e');
          emit(AuthErrorState(message: 'Erro ao fazer login: $e'));
          return;
        }
      }

      // Fallback: login local
      final users = await StorageService.getUsers();
      if (users.isEmpty) {
        emit(const AuthErrorState(message: 'Nenhum usuário cadastrado. Crie uma conta primeiro'));
        return;
      }

      final userData = users.firstWhere(
        (u) => u['email'].toString().toLowerCase() == email && u['password'] == password,
        orElse: () => {},
      );

      if (userData.isEmpty) {
        emit(const AuthErrorState(message: 'Email ou senha incorretos'));
        return;
      }

      await StorageService.saveUser(userData);
      emit(AuthAuthenticatedState(user: _mapToUser(userData)));
    } catch (e) {
      emit(const AuthErrorState(message: 'Erro ao fazer login. Tente novamente'));
    }
  }

  Future<void> _onSignup(
    AuthSignupEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    try {
      final email = event.email.trim().toLowerCase();
      final name = event.name.trim();
      final password = event.password;

      if (email.isEmpty || name.isEmpty || password.isEmpty) {
        emit(const AuthErrorState(message: 'Todos os campos são obrigatórios'));
        return;
      }

      if (password.length < 8) {
        emit(const AuthErrorState(message: 'Senha deve ter pelo menos 8 caracteres'));
        return;
      }

      if (name.length < 3 || name.length > 50) {
        emit(const AuthErrorState(message: 'Nome deve ter entre 3 e 50 caracteres'));
        return;
      }

      // Garantir Firebase está pronto
      // Firebase check

      // Criar conta no Firebase Auth
      if (_isFirebaseAvailable) {
        try {
          debugPrint('🔐 Iniciando criação de conta Firebase para: $email');
          
          final credential = await _firebaseAuth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          
          debugPrint('✅ Credencial criada: ${credential.user?.uid}');
          
          if (credential.user != null) {
            // Salvar dados adicionais no Firestore
            // O email já foi verificado via EmailJS antes de chegar aqui
            debugPrint('📝 Salvando dados no Firestore...');
            
            await _firestore.collection('users').doc(credential.user!.uid).set({
              'email': email,
              'name': name,
              'createdAt': FieldValue.serverTimestamp(),
              'emailVerified': true, // Já verificado via EmailJS
              'followers': 0,
              'following': 0,
              'favorites': 0,
              'rankingsCount': 0,
              'bio': '',
              'photoUrl': '',
            });

            debugPrint('✅ Conta criada com sucesso para: $email');
            
            // Login automático após cadastro
            emit(AuthAuthenticatedState(user: User(
              id: credential.user!.uid,
              email: credential.user!.email ?? email,
              name: name,
              createdAt: DateTime.now(),
            )));
            return;
          }
        } on fb.FirebaseAuthException catch (e) {
          debugPrint('❌ FirebaseAuthException: ${e.code} - ${e.message}');
          String message = 'Erro ao criar conta';
          if (e.code == 'email-already-in-use') {
            message = 'Este email já está cadastrado. Faça login.';
          } else if (e.code == 'weak-password') {
            message = 'Senha muito fraca. Use pelo menos 6 caracteres';
          } else if (e.code == 'invalid-email') {
            message = 'Email inválido';
          } else if (e.code == 'operation-not-allowed') {
            message = 'Cadastro com email/senha não está habilitado';
          } else if (e.code == 'network-request-failed') {
            message = 'Erro de conexão. Verifique sua internet';
          } else {
            message = e.message ?? 'Erro de autenticação: ${e.code}';
          }
          emit(AuthErrorState(message: message));
          return;
        } on FirebaseException catch (e) {
          debugPrint('❌ FirebaseException: ${e.code} - ${e.message}');
          String message = 'Erro ao salvar dados';
          if (e.code == 'permission-denied') {
            message = 'Permissão negada. Tente novamente.';
          } else {
            message = e.message ?? 'Erro do Firebase: ${e.code}';
          }
          emit(AuthErrorState(message: message));
          return;
        } catch (e, stackTrace) {
          debugPrint('❌ Erro inesperado no signup: $e');
          debugPrint('📍 StackTrace: $stackTrace');
          // Mostrar erro real para debug
          emit(AuthErrorState(message: 'Erro: ${e.toString()}'));
          return;
        }
      } else {
        debugPrint('⚠️ Firebase não está disponível para signup');
        emit(const AuthErrorState(message: 'Firebase não disponível'));
        return;
      }

      // Fallback: criar conta localmente
      final users = await StorageService.getUsers();
      final emailExists = users.any((u) => u['email'].toString().toLowerCase() == email);

      if (emailExists) {
        emit(const AuthErrorState(message: 'Email já cadastrado'));
        return;
      }

      final userData = {
        'id': const Uuid().v4(),
        'email': email,
        'name': name,
        'password': password,
        'createdAt': DateTime.now().toIso8601String(),
      };

      await StorageService.saveUser(userData);
      emit(const AuthSuccessState(message: 'Cadastro realizado com sucesso!'));
      await Future.delayed(const Duration(milliseconds: 300));
      emit(AuthAuthenticatedState(user: _mapToUser(userData)));
    } catch (e) {
      emit(const AuthErrorState(message: 'Erro ao cadastrar. Tente novamente'));
    }
  }

  Future<void> _onLogout(
    AuthLogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    try {
      // Logout do Firebase
      if (_isFirebaseAvailable) {
        await _firebaseAuth.signOut();
        debugPrint('✅ Logout Firebase');
      }
      
      await StorageService.clearUser();
      emit(const AuthUnauthenticatedState());
    } catch (e) {
      emit(AuthErrorState(message: 'Erro ao fazer logout: $e'));
    }
  }

  Future<void> _onGoogleSignIn(
    AuthGoogleSignInEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    try {
      await Future.delayed(const Duration(milliseconds: 1200));

      // Gera email único para Google Sign-In
      final randomId = const Uuid().v4().substring(0, 8);
      final googleEmail = 'google_user_$randomId@notopo.local';

      // Verifica se usuário já existe
      final users = await StorageService.getUsers();
      var userData = users.firstWhere(
        (u) => u['email'] == googleEmail,
        orElse: () => {},
      );

      if (userData.isEmpty) {
        // Novo usuário Google
        userData = {
          'id': const Uuid().v4(),
          'email': googleEmail,
          'name': 'Google User $randomId',
          'password': 'google_auth_${const Uuid().v4()}',
          'createdAt': DateTime.now().toIso8601String(),
          'rankings': [],
          'authProvider': 'google',
        };
      }

      await StorageService.saveUser(userData);
      emit(AuthAuthenticatedState(user: _mapToUser(userData)));
    } catch (e) {
      emit(AuthErrorState(message: 'Erro ao fazer login com Google'));
    }
  }

  _mapToUser(Map<String, dynamic> data) {
    try {
      return User(
        id: data['id'] as String? ?? '',
        email: data['email'] as String? ?? '',
        name: data['name'] as String? ?? '',
        avatarId: data['avatarId'] as String?,
        bio: data['bio'] as String?,
        snapText: data['snapText'] as String?,
        snapExpiresAt: data['snapExpiresAt'] != null
            ? DateTime.parse(data['snapExpiresAt'] as String)
            : null,
        createdAt: data['createdAt'] != null
            ? DateTime.parse(data['createdAt'] as String)
            : DateTime.now(),
        rankingsCreated:
            List<String>.from(data['rankings'] as List? ?? []),
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> _onSendVerificationEmail(
    AuthSendVerificationEmailEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      if (_isFirebaseAvailable) {
        final user = _firebaseAuth.currentUser;
        if (user != null && !user.emailVerified) {
          await user.sendEmailVerification();
          emit(AuthEmailVerificationSentState(
            email: user.email ?? '',
            message: 'Email de verificação reenviado!',
          ));
        }
      }
    } catch (e) {
      emit(AuthErrorState(message: 'Erro ao enviar email: $e'));
    }
  }

  Future<void> _onCheckEmailVerified(
    AuthCheckEmailVerifiedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoadingState());
    try {
      if (_isFirebaseAvailable) {
        // Recarregar usuário para pegar status atualizado
        await _firebaseAuth.currentUser?.reload();
        final user = _firebaseAuth.currentUser;
        
        if (user != null) {
          if (user.emailVerified) {
            // Atualizar Firestore
            await _firestore.collection('users').doc(user.uid).update({
              'emailVerified': true,
            });
            
            // Buscar dados do usuário
            final userDoc = await _firestore.collection('users').doc(user.uid).get();
            String userName = '';
            if (userDoc.exists) {
              userName = userDoc.data()?['name'] ?? '';
            }
            
            debugPrint('✅ Email verificado com sucesso!');
            emit(const AuthEmailVerifiedState());
            await Future.delayed(const Duration(milliseconds: 500));
            
            emit(AuthAuthenticatedState(user: User(
              id: user.uid,
              email: user.email ?? '',
              name: userName,
              createdAt: DateTime.now(),
            )));
          } else {
            emit(AuthEmailNotVerifiedState(email: user.email ?? ''));
          }
        } else {
          emit(const AuthUnauthenticatedState());
        }
      }
    } catch (e) {
      emit(AuthErrorState(message: 'Erro ao verificar email: $e'));
    }
  }

  Future<void> _onResendVerificationEmail(
    AuthResendVerificationEmailEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      if (_isFirebaseAvailable) {
        final user = _firebaseAuth.currentUser;
        if (user != null) {
          await user.sendEmailVerification();
          emit(AuthEmailVerificationSentState(
            email: user.email ?? '',
            message: 'Email reenviado! Verifique sua caixa de entrada.',
          ));
        }
      }
    } catch (e) {
      emit(AuthErrorState(message: 'Aguarde alguns minutos antes de reenviar'));
    }
  }
}
