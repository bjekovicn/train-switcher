import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/feedback/data/sources/feedback_firestore_source.dart';
import '/app/feedback/domain/feedback_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: FeedbackRepository)
class FeedbackRepositoryImpl implements FeedbackRepository {
  FeedbackRepositoryImpl(this._source);

  final FeedbackFirestoreSource _source;

  @override
  Future<Either<Failure, Unit>> sendSuggestion({required String text, required String language}) async {
    try {
      await _source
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
