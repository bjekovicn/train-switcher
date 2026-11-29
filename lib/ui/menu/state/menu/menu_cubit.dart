import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/common/domain/game_mode.dart';
import '/app/scores/domain/score_repository.dart';
import '/ui/menu/state/menu/menu_state.dart';

@injectable
class MenuCubit extends Cubit<MenuState> {
  MenuCubit(this._scores) : super(const MenuState()) {
    refresh();
  }

  final ScoreRepository _scores;

  /// Reads the best scores again (after a game).
  void refresh() => emit(MenuState(bestEndless: _scores.best(GameMode.endless), bestRide: _scores.best(GameMode.ride)));
}
