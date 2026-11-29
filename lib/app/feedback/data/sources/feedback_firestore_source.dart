import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:injectable/injectable.dart';

/// Writes suggestions to Firestore (`suggestions` collection) as an anonymous user.
///
/// Firebase starts here, on the first suggestion, not at app start: the game never waits for it
/// and keeps working without it. Until the Firebase config files are added
/// (`google-services.json`, `GoogleService-Info.plist`), sending simply fails.
@lazySingleton
class FeedbackFirestoreSource {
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
