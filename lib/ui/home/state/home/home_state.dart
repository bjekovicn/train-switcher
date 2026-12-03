import 'package:equatable/equatable.dart';

import '/app/leaderboard/domain/leaderboard_entry.dart';
import '/app/leaderboard/domain/leaderboard_period.dart';

enum LeaderboardStatus { loading, ready, notConfigured, notSignedIn, offline, unavailable }

class HomeState extends Equatable {
  const HomeState({
    this.best = 0,
    this.period = LeaderboardPeriod.week,
    this.status = LeaderboardStatus.loading,
    this.entries = const {},
  });

  /// Best points on this device.
  final int best;
  final LeaderboardPeriod period;
  final LeaderboardStatus status;
  final Map<LeaderboardPeriod, List<LeaderboardEntry>> entries;

  List<LeaderboardEntry> get shown => entries[period] ?? const [];

  HomeState copyWith({
    int? best,
    LeaderboardPeriod? period,
    LeaderboardStatus? status,
    Map<LeaderboardPeriod, List<LeaderboardEntry>>? entries,
  }) => HomeState(
    best: best ?? this.best,
    period: period ?? this.period,
    status: status ?? this.status,
    entries: entries ?? this.entries,
  );

  @override
  List<Object?> get props => [best, period, status, entries];
}
