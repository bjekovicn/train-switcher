import 'package:equatable/equatable.dart';

import '/core/error_handling/failure.dart';

enum SuggestionStatus { idle, sending, sent, failed }

class SuggestionState extends Equatable {
  const SuggestionState({this.status = SuggestionStatus.idle, this.failure});

  final SuggestionStatus status;
  final Failure? failure;

  bool get isSending => status == SuggestionStatus.sending;

  @override
  List<Object?> get props => [status, failure?.type];
}
