import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:injectable/injectable.dart';

/// Writes suggestions to Firestore (`suggestions` collection) as an anonymous user.
///
/// Firebase normally starts in `main` (`configureFirebase`); if that failed, it is tried again
/// here on the next suggestion. Without the Firebase config file, sending simply fails.
@lazySingleton
class SuggestionsFirestoreService {
  Future<FirebaseApp>? _app;
  Future<User?>? _pendingSignIn;

  Future<FirebaseApp> _ready() => _app ??= Firebase.initializeApp().catchError((Object e) {
    _app = null;
    throw e;
  });

  Future<User?> _user() async {
    await _ready();
    final FirebaseAuth auth = FirebaseAuth.instance;
    if (auth.currentUser != null) {
      return auth.currentUser;
    }
    // Callers at the same time share one sign-in, so they never make two anonymous users.
    return _pendingSignIn ??= auth.signInAnonymously().then((c) => c.user).whenComplete(() => _pendingSignIn = null);
  }

  Future<void> sendSuggestion({required String text, required String language, required String platform}) async {
    final User? user = await _user();
    if (user == null) {
      throw StateError('Firebase sign-in failed');
    }
    await FirebaseFirestore.instance.collection('suggestions').add({
      'comment': text,
      'language': language,
      'platform': platform,
      'timestamp': FieldValue.serverTimestamp(),
      'userUuid': user.uid,
    });
  }
}
