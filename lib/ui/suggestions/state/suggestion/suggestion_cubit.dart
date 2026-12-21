import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/suggestions/domain/repositories/suggestions_repository.dart';
import '/ui/suggestions/state/suggestion/suggestion_state.dart';

/// Sends a player's suggestion.
@injectable
class SuggestionCubit extends Cubit<SuggestionState> {
  SuggestionCubit(this._feedback) : super(const SuggestionState());

  final SuggestionsRepository _feedback;

  /// Minimum length, so an empty or one-letter message is not sent.
  static const int minLength = 3;

  /// Sends once: a second tap while it is sending, or after it was sent (the screen is closing), does nothing.
  Future<void> send(String text, String language) async {
    if (state.isSending || state.status == SuggestionStatus.sent || text.trim().length < minLength) {
      return;
    }
    emit(const SuggestionState(status: SuggestionStatus.sending));
    final r = await _feedback.sendSuggestion(text: text, language: language);
    if (isClosed) {
      return;
    }
    emit(
      r.match(
        (f) => SuggestionState(status: SuggestionStatus.failed, failure: f),
        (_) => const SuggestionState(status: SuggestionStatus.sent),
      ),
    );
  }
}
