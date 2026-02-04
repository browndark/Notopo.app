// Domain Entity - Ranking
import 'package:equatable/equatable.dart';

class RankingItem extends Equatable {
  final String id;
  final String name;
  final int position;
  final int votes;
  final DateTime addedAt;

  const RankingItem({
    required this.id,
    required this.name,
    required this.position,
    required this.votes,
    required this.addedAt,
  });

  @override
  List<Object?> get props => [id, name, position, votes, addedAt];

  RankingItem copyWith({
    String? id,
    String? name,
    int? position,
    int? votes,
    DateTime? addedAt,
  }) {
    return RankingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      votes: votes ?? this.votes,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}

class Ranking extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final String creatorId;
  final String creatorName;
  final List<RankingItem> items;
  final int totalVotes;
  final List<String> comments;
  final DateTime createdAt;
  final int durationDays;
  final int likes;
  final bool isPublished;

  const Ranking({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.creatorId,
    required this.creatorName,
    required this.items,
    required this.totalVotes,
    this.comments = const [],
    required this.createdAt,
    this.durationDays = 7,
    this.likes = 0,
    this.isPublished = true,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    category,
    creatorId,
    creatorName,
    items,
    totalVotes,
    comments,
    createdAt,
    durationDays,
    likes,
    isPublished,
  ];

  Ranking copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? creatorId,
    String? creatorName,
    List<RankingItem>? items,
    int? totalVotes,
    List<String>? comments,
    DateTime? createdAt,
    int? durationDays,
    int? likes,
    bool? isPublished,
  }) {
    return Ranking(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      creatorId: creatorId ?? this.creatorId,
      creatorName: creatorName ?? this.creatorName,
      items: items ?? this.items,
      totalVotes: totalVotes ?? this.totalVotes,
      comments: comments ?? this.comments,
      createdAt: createdAt ?? this.createdAt,
      durationDays: durationDays ?? this.durationDays,
      likes: likes ?? this.likes,
      isPublished: isPublished ?? this.isPublished,
    );
  }
}
