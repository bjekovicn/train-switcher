package com.nb.trainswitcher

import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import com.google.android.gms.common.api.ApiException
import com.google.android.gms.games.PlayGames
import com.google.android.gms.games.PlayGamesSdk
import com.google.android.gms.games.leaderboard.LeaderboardScore
import com.google.android.gms.games.leaderboard.LeaderboardVariant
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

/**
 * Reads the Play Games leaderboard without avatars. The games_services plugin loads every player's avatar
 * one after another before it answers, which can take many seconds or never finish; here the rows come back
 * as soon as Play Games has them, with the real error code when it refuses.
 */
class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Play Games v2 must be initialized before any sign-in or leaderboard call (the games_services plugin
        // does not do it); it also starts Google's automatic sign-in at launch.
        PlayGamesSdk.initialize(this)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "trainswitcher/leaderboard")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSignedIn" -> isSignedIn(result)
                    "playerId" -> playerId(result)
                    "top" -> top(call.argument<String>("id")!!, call.argument<Int>("count") ?: 20, result)
                    "me" -> me(call.argument<String>("id")!!, result)
                    else -> result.notImplemented()
                }
            }
        // The suggestion box talks to Firebase over plain HTTPS (no Firestore/Auth SDKs, which were megabytes of
        // the app). Firebase's Android SDKs send the package and signing certificate with each request so an API key
        // restricted to this app still accepts it; these are the same values.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "trainswitcher/app")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "identity" -> result.success(mapOf("package" to packageName, "cert" to certSha1()))
                    else -> result.notImplemented()
                }
            }
    }

    /** SHA-1 of the signing certificate as upper-case hex without colons (the X-Android-Cert header), or null. */
    @Suppress("DEPRECATION")
    private fun certSha1(): String? = try {
        val cert = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val info = packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES).signingInfo
            // The history lists rotated certificates oldest first; the current one is last.
            if (info?.hasMultipleSigners() == true) info.apkContentsSigners?.firstOrNull()
            else info?.signingCertificateHistory?.lastOrNull()
        } else {
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNATURES).signatures?.firstOrNull()
        }
        cert?.let { c -> MessageDigest.getInstance("SHA-1").digest(c.toByteArray()).joinToString("") { "%02X".format(it) } }
    } catch (e: Exception) {
        null
    }

    private fun isSignedIn(result: MethodChannel.Result) {
        PlayGames.getGamesSignInClient(this).isAuthenticated
            .addOnSuccessListener { result.success(it.isAuthenticated) }
            .addOnFailureListener { fail(result, it) }
    }

    private fun playerId(result: MethodChannel.Result) {
        PlayGames.getPlayersClient(this).currentPlayer
            .addOnSuccessListener { result.success(it?.playerId) }
            .addOnFailureListener { fail(result, it) }
    }

    private fun top(id: String, count: Int, result: MethodChannel.Result) {
        PlayGames.getLeaderboardsClient(this)
            .loadTopScores(
                id,
                LeaderboardVariant.TIME_SPAN_ALL_TIME,
                LeaderboardVariant.COLLECTION_PUBLIC,
                count,
                true,
            )
            .addOnSuccessListener { data ->
                val scores = data.get()
                if (scores == null) {
                    result.error("no_data", "Play Games returned no leaderboard data", null)
                    return@addOnSuccessListener
                }
                val rows = scores.scores.map { row(it) }
                scores.release()
                result.success(rows)
            }
            .addOnFailureListener { fail(result, it) }
    }

    /** The player's own best and rank; null when they have no score on this leaderboard yet. */
    private fun me(id: String, result: MethodChannel.Result) {
        PlayGames.getLeaderboardsClient(this)
            .loadCurrentPlayerLeaderboardScore(
                id,
                LeaderboardVariant.TIME_SPAN_ALL_TIME,
                LeaderboardVariant.COLLECTION_PUBLIC,
            )
            .addOnSuccessListener { data -> result.success(data.get()?.let { row(it) }) }
            .addOnFailureListener { fail(result, it) }
    }

    private fun row(s: LeaderboardScore): Map<String, Any?> = mapOf(
        "rank" to s.rank,
        "name" to s.scoreHolderDisplayName,
        "playerId" to s.scoreHolder?.playerId,
        "score" to s.rawScore,
        "tag" to s.scoreTag,
    )

    private fun fail(result: MethodChannel.Result, e: Exception) {
        val code = if (e is ApiException) "${e.statusCode}" else e.javaClass.simpleName
        result.error(code, e.localizedMessage ?: e.toString(), null)
    }
}
