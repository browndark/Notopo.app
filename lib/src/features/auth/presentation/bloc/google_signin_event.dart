part of 'google_signin_bloc.dart';

abstract class GoogleSignInEvent extends Equatable {
  const GoogleSignInEvent();

  @override
  List<Object?> get props => [];
}

class GoogleSignInRequested extends GoogleSignInEvent {
  const GoogleSignInRequested();
}

class GoogleSignOutRequested extends GoogleSignInEvent {
  const GoogleSignOutRequested();
}

class CheckUserSignedInRequested extends GoogleSignInEvent {
  const CheckUserSignedInRequested();
}

class GoogleSignInProfileLoadRequested extends GoogleSignInEvent {
  final String userId;

  const GoogleSignInProfileLoadRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

class GoogleSignInProfileUpdateRequested extends GoogleSignInEvent {
  final String userId;
  final String? displayName;
  final String? photoUrl;

  const GoogleSignInProfileUpdateRequested({
    required this.userId,
    this.displayName,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [userId, displayName, photoUrl];
}
