import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/audio/domain/entities/audio_sound.dart';
import '/app/audio/domain/repositories/audio_repository.dart';
import '/app/daily/domain/repositories/daily_repository.dart';
import '/app/garage/domain/entities/announcement_entity.dart';
import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/logic/garage_progress.dart';
import '/app/garage/domain/repositories/garage_repository.dart';
import '/app/junction/domain/repositories/junction_repository.dart';
import '/app/stats/domain/repositories/stats_repository.dart';
import '/ui/garage/state/garage_state.dart';

/// The garage: every locomotive, the unlocked ones to choose from, and how far the player is from the others.
/// Locomotives are never bought; each one unlocks at a milestone (Faza C, Nick 6.12.).
@injectable
class GarageCubit extends Cubit<GarageState> {
  GarageCubit(
    this._garage,
    this._sounds,
    StatsRepository stats,
    DailyRepository daily,
    JunctionRepository junction,
    @factoryParam Locomotive? start,
  ) : super(
        GarageState(
          order: _ordered(_garage.owned),
          loco: start ?? _garage.selected,
          owned: _garage.owned,
          selected: _garage.selected,
          unseen: _garage.unseen,
          progress: GarageProgress.of(
            stats.stats,
            stars: daily.stars,
            week: daily.weekDone,
            junction: junction.chaptersCleared,
          ),
        ),
      ) {
    _seen();
  }

  static List<Locomotive> _ordered(Set<Locomotive> owned) => [
    ...Locomotive.values.where(owned.contains),
    ...Locomotive.values.where((l) => !owned.contains(l)),
  ];

  final GarageRepository _garage;
  final AudioRepository _sounds;

  /// Shows [loco] on the stage.
  void show(Locomotive loco) {
    if (loco == state.loco) {
      return;
    }
    emit(state.copyWith(loco: loco));
    _seen();
  }

  /// Shows the locomotive [delta] places further in the list; at either end nothing happens.
  void next(int delta) {
    final int i = state.index + delta;
    if (i >= 0 && i < state.order.length) {
      show(state.order[i]);
    }
  }

  // an unlocked locomotive is no longer new once it was on the stage
  void _seen() {
    final Locomotive l = state.loco;
    if (state.owned.contains(l) && state.unseen.contains(l)) {
      _garage.markSeen(l);
      emit(state.copyWith(unseen: {...state.unseen}..remove(l)));
    }
  }

  /// A tap on the stage: the locomotive's horn.
  void horn() => _sounds.play(state.loco.horn);

  /// Drives the locomotive on the stage from the next game: its horn and the chime (with its announcement).
  Future<void> choose() async {
    final Locomotive l = state.loco;
    if (!state.isOwned || l == state.selected) {
      return;
    }
    await _garage.select(l);
    emit(state.copyWith(selected: _garage.selected));
    _sounds.play(l.horn);
    if (l.chimes) {
      Future<void>.delayed(const Duration(milliseconds: 1500), () {
        if (isClosed) {
          return;
        }
        _sounds.play(AudioSound.stationChime);
        final AnnouncementEntity? a = l.announcement;
        if (a != null) {
          Future<void>.delayed(const Duration(milliseconds: 1100), () {
            if (!isClosed) {
              _sounds.announce(a.language, a.departing);
            }
          });
        }
      });
    }
  }

  @override
  Future<void> close() {
    _sounds.stopAnnouncement();
    return super.close();
  }
}
