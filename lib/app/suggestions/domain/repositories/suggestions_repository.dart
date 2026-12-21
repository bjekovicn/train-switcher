import 'package:fpdart/fpdart.dart';

import '/core/error_handling/failure.dart';

/// Suggestions from players, sent to the developers.
abstract interface class SuggestionsRepository {
  Future<Either<Failure, Unit>> sendSuggestion({required String text, required String language});
}
