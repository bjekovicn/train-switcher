import 'package:equatable/equatable.dart';

import '/app/leaderboard/domain/leaderboard_top.dart';

enum LeaderboardStatus { loading, ready, notConfigured, notSignedIn, offline }

class HomeState extends Equatable {
  const HomeState({this.best = 0, this.status = LeaderboardStatus.loading, this.top});

  /// Best points on this device.
  final int best;
  final LeaderboardStatus status;

  /// The all-time top 20 and the player's own place; null until loaded.
  final LeaderboardTop? top;

  HomeState copyWith({int? best, LeaderboardStatus? status, LeaderboardTop? top}) =>
      HomeState(best: best ?? this.best, status: status ?? this.status, top: top ?? this.top);

  @override
  List<Object?> get props => [best, status, top];
}
