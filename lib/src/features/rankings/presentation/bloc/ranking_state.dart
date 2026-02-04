import 'package:equatable/equatable.dart';
import '../../domain/entities/ranking.dart';

abstract class RankingState extends Equatable {
  const RankingState();

  @override
  List<Object?> get props => [];
}

class RankingInitialState extends RankingState {
  const RankingInitialState();
}

class RankingLoadingState extends RankingState {
  const RankingLoadingState();
}

class RankingsLoadedState extends RankingState {
  final List<Ranking> rankings;

  const RankingsLoadedState({required this.rankings});

  @override
  List<Object?> get props => [rankings];
}

class RankingDetailLoadedState extends RankingState {
  final Ranking ranking;

  const RankingDetailLoadedState({required this.ranking});

  @override
  List<Object?> get props => [ranking];
}

class RankingErrorState extends RankingState {
  final String message;

  const RankingErrorState({required this.message});

  @override
  List<Object?> get props => [message];
}

class RankingSuccessState extends RankingState {
  final String message;

  const RankingSuccessState({required this.message});

  @override
  List<Object?> get props => [message];
}

class RankingVotedState extends RankingState {
  final String message;
  final int newVotes;

  const RankingVotedState({
    required this.message,
    required this.newVotes,
  });

  @override
  List<Object?> get props => [message, newVotes];
}
