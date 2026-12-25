import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/suggestions/data/services/suggestions_firestore_service.dart';
import '/app/suggestions/domain/repositories/suggestions_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: SuggestionsRepository)
class SuggestionsRepositoryImpl implements SuggestionsRepository {
  SuggestionsRepositoryImpl(this._service);

  final SuggestionsFirestoreService _service;

  @override
  Future<Either<Failure, Unit>> sendSuggestion({required String text, required String language}) async {
    try {
      await _service
          .sendSuggestion(text: text.trim(), language: language, platform: Platform.operatingSystem)
          .timeout(const Duration(seconds: 15));
      return right(unit);
    } catch (e, st) {
      return left(
        FailureMapper.fromException(e, stack: st, where: 'feedback.sendSuggestion', fallback: FailureType.network),
      );
    }
  }
}
