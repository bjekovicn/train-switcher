import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/feedback/domain/feedback_repository.dart';
import '/ui/suggestions/state/suggestion/suggestion_state.dart';

/// Sends a player's suggestion.
@injectable
class SuggestionCubit extends Cubit<SuggestionState> {
  SuggestionCubit(this._feedback) : super(const SuggestionState());

  final FeedbackRepository _feedback;

  /// Minimum length, so an empty or one-letter message is not sent.
  static const int minLength = 3;

  Future<void> send(String text, String language) async {
    if (state.isSending || text.trim().length < minLength) {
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
