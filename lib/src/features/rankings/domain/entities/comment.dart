// Domain Entity - Comment
import 'package:equatable/equatable.dart';

class Comment extends Equatable {
  final String id;
  final String rankingId;
  final String userId;
  final String username;
  final String content;
  final DateTime createdAt;
  final int likes;
  final List<String> likedBy;

  const Comment({
    required this.id,
    required this.rankingId,
    required this.userId,
    required this.username,
    required this.content,
    required this.createdAt,
    this.likes = 0,
    this.likedBy = const [],
  });

  @override
  List<Object?> get props => [
    id,
    rankingId,
    userId,
    username,
    content,
    createdAt,
    likes,
    likedBy,
  ];

  Comment copyWith({
    String? id,
    String? rankingId,
    String? userId,
    String? username,
    String? content,
    DateTime? createdAt,
    int? likes,
    List<String>? likedBy,
  }) {
    return Comment(
      id: id ?? this.id,
      rankingId: rankingId ?? this.rankingId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      likedBy: likedBy ?? this.likedBy,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rankingId': rankingId,
      'userId': userId,
      'username': username,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'likes': likes,
      'likedBy': likedBy,
    };
  }

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? '',
      rankingId: json['rankingId'] ?? '',
      userId: json['userId'] ?? '',
      username: json['username'] ?? '',
      content: json['content'] ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      likes: json['likes'] ?? 0,
      likedBy: List<String>.from(json['likedBy'] ?? []),
    );
  }
}
