import 'package:equatable/equatable.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/logic/garage_progress.dart';

class GarageState extends Equatable {
  const GarageState({
    this.index = 0,
    this.owned = const {Locomotive.classic},
    this.selected = Locomotive.classic,
    this.unseen = const {},
    this.progress = const GarageProgress(),
  });

  /// The locomotive on the stage.
  final int index;
  final Set<Locomotive> owned;
  final Locomotive selected;
  final Set<Locomotive> unseen;
  final GarageProgress progress;

  Locomotive get loco => Locomotive.values[index];

  bool get isOwned => owned.contains(loco);

  GarageState copyWith({int? index, Set<Locomotive>? owned, Locomotive? selected, Set<Locomotive>? unseen}) =>
      GarageState(
        index: index ?? this.index,
        owned: owned ?? this.owned,
        selected: selected ?? this.selected,
        unseen: unseen ?? this.unseen,
        progress: progress,
      );

  @override
  List<Object?> get props => [index, owned, selected, unseen];
}
