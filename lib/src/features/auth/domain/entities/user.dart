// Domain Entity - User
import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? avatar;
  final String? avatarId;
  final String? bio;
  final String? snapText;
  final DateTime? snapExpiresAt;
  final List<String> snapPhotos;
  final DateTime createdAt;
  final List<String> rankingsCreated;
  final List<String> followingUsers;
  final List<String> followers;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.avatar,
    this.avatarId,
    this.bio,
    this.snapText,
    this.snapExpiresAt,
    this.snapPhotos = const [],
    required this.createdAt,
    this.rankingsCreated = const [],
    this.followingUsers = const [],
    this.followers = const [],
  });

  @override
  List<Object?> get props => [
    id,
    email,
    name,
    avatar,
    avatarId,
    bio,
    snapText,
    snapExpiresAt,
    snapPhotos,
    createdAt,
    rankingsCreated,
    followingUsers,
    followers,
  ];

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? avatar,
    String? avatarId,
    String? bio,
    String? snapText,
    DateTime? snapExpiresAt,
    List<String>? snapPhotos,
    DateTime? createdAt,
    List<String>? rankingsCreated,
    List<String>? followingUsers,
    List<String>? followers,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      avatarId: avatarId ?? this.avatarId,
      bio: bio ?? this.bio,
      snapText: snapText ?? this.snapText,
      snapExpiresAt: snapExpiresAt ?? this.snapExpiresAt,
      snapPhotos: snapPhotos ?? this.snapPhotos,
      createdAt: createdAt ?? this.createdAt,
      rankingsCreated: rankingsCreated ?? this.rankingsCreated,
      followingUsers: followingUsers ?? this.followingUsers,
      followers: followers ?? this.followers,
    );
  }
}
