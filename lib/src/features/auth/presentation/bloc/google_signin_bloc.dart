import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../auth/data/datasources/google_signin_service.dart';

part 'google_signin_event.dart';
part 'google_signin_state.dart';

class GoogleSignInBloc extends Bloc<GoogleSignInEvent, GoogleSignInState> {
  final GoogleSignInService googleSignInService;

  GoogleSignInBloc({required this.googleSignInService})
      : super(const GoogleSignInInitial()) {
    on<GoogleSignInRequested>(_onGoogleSignInRequested);
    on<GoogleSignOutRequested>(_onGoogleSignOutRequested);
    on<CheckUserSignedInRequested>(_onCheckUserSignedInRequested);
    on<GoogleSignInProfileLoadRequested>(_onProfileLoadRequested);
    on<GoogleSignInProfileUpdateRequested>(_onProfileUpdateRequested);
  }

  /// Realiza o login com Google
  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<GoogleSignInState> emit,
  ) async {
    emit(const GoogleSignInLoading());

    try {
      final userCredential = await googleSignInService.signInWithGoogle();

      if (userCredential == null) {
        emit(const GoogleSignInError(
          message: 'Login cancelado pelo usuário',
          code: 'USER_CANCELLED',
        ));
        return;
      }

      final user = userCredential.user;
      if (user == null) {
        emit(const GoogleSignInError(
          message: 'Erro ao obter dados do usuário',
          code: 'USER_NOT_FOUND',
        ));
        return;
      }

      emit(GoogleSignInSuccess(
        userId: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
      ));
    } on FirebaseAuthException catch (e) {
      emit(GoogleSignInError(
        message: e.message ?? 'Erro de autenticação',
        code: e.code,
      ));
    } catch (e) {
      emit(GoogleSignInError(
        message: e.toString(),
        code: 'UNKNOWN_ERROR',
      ));
    }
  }

  /// Realiza o logout do Google
  Future<void> _onGoogleSignOutRequested(
    GoogleSignOutRequested event,
    Emitter<GoogleSignInState> emit,
  ) async {
    emit(const GoogleSignInLoading());

    try {
      await googleSignInService.signOutGoogle();
      emit(const GoogleSignOutSuccess());
    } catch (e) {
      emit(GoogleSignInError(
        message: 'Erro ao fazer logout',
        code: 'LOGOUT_ERROR',
      ));
    }
  }

  /// Verifica se o usuário está autenticado
  Future<void> _onCheckUserSignedInRequested(
    CheckUserSignedInRequested event,
    Emitter<GoogleSignInState> emit,
  ) async {
    try {
      final isSignedIn = await googleSignInService.isUserSignedIn();

      if (!isSignedIn) {
        emit(const GoogleSignInNotSignedIn());
        return;
      }

      final user = await googleSignInService.getCurrentUser();
      if (user == null) {
        emit(const GoogleSignInNotSignedIn());
        return;
      }

      emit(GoogleSignInSuccess(
        userId: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
      ));
    } catch (e) {
      emit(GoogleSignInError(
        message: e.toString(),
        code: 'CHECK_ERROR',
      ));
    }
  }

  /// Carrega dados de perfil do usuário
  Future<void> _onProfileLoadRequested(
    GoogleSignInProfileLoadRequested event,
    Emitter<GoogleSignInState> emit,
  ) async {
    emit(const GoogleSignInLoading());

    try {
      final user = await googleSignInService.getCurrentUser();
      if (user == null) {
        emit(const GoogleSignInError(
          message: 'Usuário não encontrado',
          code: 'USER_NOT_FOUND',
        ));
        return;
      }

      final profileData = await googleSignInService.getUserProfileData(user);
      emit(GoogleSignInProfileLoaded(profileData));
    } catch (e) {
      emit(GoogleSignInError(
        message: 'Erro ao carregar perfil',
        code: 'PROFILE_LOAD_ERROR',
      ));
    }
  }

  /// Atualiza dados de perfil do usuário
  Future<void> _onProfileUpdateRequested(
    GoogleSignInProfileUpdateRequested event,
    Emitter<GoogleSignInState> emit,
  ) async {
    emit(const GoogleSignInLoading());

    try {
      await googleSignInService.updateUserProfile(
        uid: event.userId,
        displayName: event.displayName,
        photoUrl: event.photoUrl,
      );

      emit(const GoogleSignInProfileUpdated('Perfil atualizado com sucesso'));
    } catch (e) {
      emit(GoogleSignInError(
        message: 'Erro ao atualizar perfil',
        code: 'PROFILE_UPDATE_ERROR',
      ));
    }
  }
}
