import 'package:equatable/equatable.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/logic/garage_progress.dart';

class GarageState extends Equatable {
  const GarageState({
    required this.order,
    required this.loco,
    required this.owned,
    required this.selected,
    required this.unseen,
    required this.progress,
  });

  /// Every locomotive as the garage lists them: the unlocked ones first, then the locked ones (Nick, 30.12.).
  final List<Locomotive> order;

  /// The locomotive on the stage.
  final Locomotive loco;
  final Set<Locomotive> owned;
  final Locomotive selected;
  final Set<Locomotive> unseen;
  final GarageProgress progress;

  /// Where the locomotive on the stage is in [order].
  int get index => order.indexOf(loco);

  bool get isOwned => owned.contains(loco);

  GarageState copyWith({Locomotive? loco, Set<Locomotive>? owned, Locomotive? selected, Set<Locomotive>? unseen}) =>
      GarageState(
        order: order,
        loco: loco ?? this.loco,
        owned: owned ?? this.owned,
        selected: selected ?? this.selected,
        unseen: unseen ?? this.unseen,
        progress: progress,
      );

  @override
  List<Object?> get props => [order, loco, owned, selected, unseen];
}
