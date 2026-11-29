import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  const SettingsState({required this.soundOn});

  final bool soundOn;

  @override
  List<Object?> get props => [soundOn];
}
