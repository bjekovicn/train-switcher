import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Writes suggestions to Firestore (`suggestions` collection) as an anonymous user, over Firebase's REST APIs.
///
/// The Firestore and Firebase Auth SDKs (gRPC, protobuf, reCAPTCHA and their Play services) were several megabytes
/// of the installed app for this one write, so the same two calls go over HTTPS instead: an anonymous sign-up with the
/// project's API key (Identity Toolkit), then one Firestore commit that creates the document with a server timestamp.
/// The anonymous account is kept (its refresh token in shared preferences), so one player stays one user.
///
/// Firebase normally starts in `main` (`configureFirebase`); if that failed, it is tried again here on the next
/// suggestion. Without the Firebase config file, sending simply fails.
@lazySingleton
class FeedbackFirestoreSource {
  FeedbackFirestoreSource(this._prefs);

  static const String _refreshKey = 'feedback_refresh_token';
  static const String _uidKey = 'feedback_uid';
  static const MethodChannel _app = MethodChannel('trainswitcher/app');

  final SharedPreferences _prefs;

  Future<FirebaseApp>? _firebase;
  Future<Map<String, String>>? _identity;
  Future<_Session>? _pendingSession;
  _Session? _session;

  Future<FirebaseApp> _ready() => _firebase ??= Firebase.initializeApp().catchError((Object e) {
    _firebase = null;
    throw e;
  });

  /// The package and signing certificate the Android SDKs send, so a key restricted to this app accepts the calls.
  Future<Map<String, String>> _appHeaders() => _identity ??= () async {
    if (!Platform.isAndroid) {
      return const <String, String>{};
    }
    try {
      final Map<Object?, Object?>? id = await _app.invokeMapMethod<Object?, Object?>('identity');
      return {
        if (id?['package'] is String) 'X-Android-Package': id!['package']! as String,
        if (id?['cert'] is String) 'X-Android-Cert': id!['cert']! as String,
      };
    } on PlatformException {
      return const <String, String>{};
    }
  }();

  Future<_Session> _signedIn(FirebaseOptions options) async {
    final _Session? current = _session;
    if (current != null && current.validUntil.isAfter(DateTime.now())) {
      return current;
    }
    // Callers at the same time share one sign-in, so they never make two anonymous users.
    return _pendingSession ??= _signIn(options).whenComplete(() => _pendingSession = null);
  }

  Future<_Session> _signIn(FirebaseOptions options) async {
    final String? refresh = _prefs.getString(_refreshKey);
    final String? uid = _prefs.getString(_uidKey);
    if (refresh != null && uid != null) {
      final _Response r = await _post(Uri.https('securetoken.googleapis.com', '/v1/token', {'key': options.apiKey}), {
        'grant_type': 'refresh_token',
        'refresh_token': refresh,
      }, form: true);
      if (r.ok) {
        return _keep(r.json['id_token'] as String, r.json['refresh_token'] as String, uid, r.json['expires_in']);
      }
      // A refused refresh token (account deleted or disabled) means a new anonymous user; anything else is an error.
      if (r.status != 400) {
        throw r.error('token refresh');
      }
    }
    final _Response r = await _post(
      Uri.https('identitytoolkit.googleapis.com', '/v1/accounts:signUp', {'key': options.apiKey}),
      {'returnSecureToken': true},
    );
    if (!r.ok) {
      throw r.error('anonymous sign-in');
    }
    return _keep(
      r.json['idToken'] as String,
      r.json['refreshToken'] as String,
      r.json['localId'] as String,
      r.json['expiresIn'],
    );
  }

  Future<_Session> _keep(String idToken, String refresh, String uid, Object? expiresIn) async {
    await _prefs.setString(_refreshKey, refresh);
    await _prefs.setString(_uidKey, uid);
    final int seconds = int.tryParse('$expiresIn') ?? 3600;
    // A minute of margin, so a token never runs out between here and the write.
    return _session = _Session(idToken, uid, DateTime.now().add(Duration(seconds: max(0, seconds - 60))));
  }

  Future<void> sendSuggestion({required String text, required String language, required String platform}) async {
    final FirebaseOptions options = (await _ready()).options;
    final _Session session = await _signedIn(options);
    final String database = 'projects/${options.projectId}/databases/(default)';
    final _Response r = await _post(Uri.https('firestore.googleapis.com', '/v1/$database/documents:commit'), {
      'writes': [
        {
          'update': {
            'name': '$database/documents/suggestions/${_autoId()}',
            'fields': {
              'comment': {'stringValue': text},
              'language': {'stringValue': language},
              'platform': {'stringValue': platform},
              'userUuid': {'stringValue': session.uid},
            },
          },
          'updateTransforms': [
            {'fieldPath': 'timestamp', 'setToServerValue': 'REQUEST_TIME'},
          ],
          'currentDocument': {'exists': false},
        },
      ],
    }, bearer: session.idToken);
    if (r.status == 401) {
      _session = null;
    }
    if (!r.ok) {
      throw r.error('suggestion write');
    }
  }

  /// A 20-character document id like Firestore's own `add()`.
  static String _autoId() {
    const String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final Random random = Random.secure();
    return String.fromCharCodes(Iterable.generate(20, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }

  Future<_Response> _post(Uri uri, Map<String, Object?> body, {String? bearer, bool form = false}) async {
    final HttpClient client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final HttpClientRequest request = await client.postUrl(uri);
      request.headers.contentType = form
          ? ContentType('application', 'x-www-form-urlencoded', charset: 'utf-8')
          : ContentType.json;
      (await _appHeaders()).forEach(request.headers.set);
      if (bearer != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
      }
      request.add(utf8.encode(form ? Uri(queryParameters: body.cast<String, String>()).query : jsonEncode(body)));
      final HttpClientResponse response = await request.close();
      final String text = await response.transform(utf8.decoder).join();
      Object? json;
      try {
        json = text.isEmpty ? null : jsonDecode(text);
      } on FormatException {
        json = null;
      }
      return _Response(response.statusCode, json is Map<String, Object?> ? json : const {}, text);
    } finally {
      client.close();
    }
  }
}

class _Session {
  const _Session(this.idToken, this.uid, this.validUntil);

  final String idToken;
  final String uid;
  final DateTime validUntil;
}

class _Response {
  const _Response(this.status, this.json, this.body);

  final int status;
  final Map<String, Object?> json;
  final String body;

  bool get ok => status >= 200 && status < 300;

  HttpException error(String what) =>
      HttpException('$what failed: HTTP $status ${body.length > 300 ? body.substring(0, 300) : body}');
}
