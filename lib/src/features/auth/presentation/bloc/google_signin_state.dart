part of 'google_signin_bloc.dart';

abstract class GoogleSignInState extends Equatable {
  const GoogleSignInState();

  @override
  List<Object?> get props => [];
}

class GoogleSignInInitial extends GoogleSignInState {
  const GoogleSignInInitial();
}

class GoogleSignInLoading extends GoogleSignInState {
  const GoogleSignInLoading();
}

class GoogleSignInSuccess extends GoogleSignInState {
  final String userId;
  final String email;
  final String? displayName;
  final String? photoUrl;

  const GoogleSignInSuccess({
    required this.userId,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [userId, email, displayName, photoUrl];
}

class GoogleSignOutSuccess extends GoogleSignInState {
  const GoogleSignOutSuccess();
}

class GoogleSignInNotSignedIn extends GoogleSignInState {
  const GoogleSignInNotSignedIn();
}

class GoogleSignInProfileLoaded extends GoogleSignInState {
  final Map<String, dynamic> profileData;

  const GoogleSignInProfileLoaded(this.profileData);

  @override
  List<Object?> get props => [profileData];
}

class GoogleSignInProfileUpdated extends GoogleSignInState {
  final String message;

  const GoogleSignInProfileUpdated(this.message);

  @override
  List<Object?> get props => [message];
}

class GoogleSignInError extends GoogleSignInState {
  final String message;
  final String? code;

  const GoogleSignInError({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}
