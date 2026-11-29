import 'package:equatable/equatable.dart';

class MenuState extends Equatable {
  const MenuState({this.bestEndless = 0, this.bestRide = 0});

  final int bestEndless;
  final int bestRide;

  @override
  List<Object?> get props => [bestEndless, bestRide];
}
