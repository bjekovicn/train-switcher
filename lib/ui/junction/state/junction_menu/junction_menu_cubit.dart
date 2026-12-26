import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/daily/domain/repositories/daily_repository.dart';
import '/app/garage/domain/repositories/garage_repository.dart';
import '/app/junction/domain/logic/junction_level.dart';
import '/app/junction/domain/logic/junction_levels.dart';
import '/app/junction/domain/repositories/junction_repository.dart';
import '/ui/junction/state/junction_menu/junction_menu_state.dart';

/// The Junction menu: chapters, extra lines and the daily level. [refresh] after a level.
@injectable
class JunctionMenuCubit extends Cubit<JunctionMenuState> {
  JunctionMenuCubit(this._junction, this._daily, this._garage, this._ads)
    : super(
        JunctionMenuState(next: JunctionLevels.byNumber(_junction.next), daily: JunctionLevels.daily(_junction.today)),
      ) {
    _adsChanged = _ads.changes.listen((_) => isClosed ? null : emit(state.copyWith(banner: () => _ads.bannerUnit)));
    refresh();
    final int n = state.next.number;
    emit(state.copyWith(tab: n > JunctionLevels.fixed.length ? 3 : (n - 1) ~/ JunctionLevels.perChapter));
  }

  final JunctionRepository _junction;
  final DailyRepository _daily;
  final GarageRepository _garage;
  final AdsRepository _ads;
  late final StreamSubscription<void> _adsChanged;

  void refresh() {
    final String day = _junction.today;
    emit(
      state.copyWith(
        stars: _junction.stars,
        next: JunctionLevels.byNumber(_junction.next),
        daily: JunctionLevels.daily(day),
        dailyStars: () => _junction.dailyStars(day),
        streak: _junction.dailyStreak,
        stash: _daily.stash,
        owned: _garage.owned.where((l) => l.fromJunction).toSet(),
        banner: () => _ads.bannerUnit,
      ),
    );
  }

  void showTab(int tab) => emit(state.copyWith(tab: tab));

  /// The 10 levels of the open tab; on the extra lines the ten that hold the next level.
  List<JunctionLevel> get tabLevels {
    final int first = state.tab < JunctionLevels.chapters
        ? state.tab * JunctionLevels.perChapter + 1
        : JunctionLevels.fixed.length +
              1 +
              ((state.next.number - JunctionLevels.fixed.length - 1).clamp(0, 1 << 20) ~/ 10) * 10;
    return [for (int i = 0; i < 10; i++) JunctionLevels.byNumber(first + i)];
  }

  /// Revenue of one impression of the banner on the Junction menu.
  void bannerPaid(int valueMicros, String currency, String precision) =>
      _ads.bannerPaid(place: 'junction', valueMicros: valueMicros, currency: currency, precision: precision);

  @override
  Future<void> close() {
    _adsChanged.cancel();
    return super.close();
  }
}
