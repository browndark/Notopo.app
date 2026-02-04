import 'package:equatable/equatable.dart';

abstract class RankingEvent extends Equatable {
  const RankingEvent();

  @override
  List<Object?> get props => [];
}

class FetchPopularRankingsEvent extends RankingEvent {
  const FetchPopularRankingsEvent();
}

class FetchRankingsByCategoryEvent extends RankingEvent {
  final String category;

  const FetchRankingsByCategoryEvent({required this.category});

  @override
  List<Object?> get props => [category];
}

class SearchRankingsEvent extends RankingEvent {
  final String query;

  const SearchRankingsEvent({required this.query});

  @override
  List<Object?> get props => [query];
}

class VoteOnItemEvent extends RankingEvent {
  final String rankingId;
  final String itemId;

  const VoteOnItemEvent({
    required this.rankingId,
    required this.itemId,
  });

  @override
  List<Object?> get props => [rankingId, itemId];
}

class CreateRankingEvent extends RankingEvent {
  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> items;
  final String creatorId;
  final String creatorName;
  final int durationDays;

  const CreateRankingEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.items,
    required this.creatorId,
    required this.creatorName,
    required this.durationDays,
  });

  @override
  List<Object?> get props => [id, title, description, category, items, creatorId, creatorName, durationDays];
}
