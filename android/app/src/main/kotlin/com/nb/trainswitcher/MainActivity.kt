package com.nb.trainswitcher

import android.content.pm.ActivityInfo
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import com.google.android.gms.common.api.ApiException
import com.google.android.gms.games.PlayGames
import com.google.android.gms.games.PlayGamesSdk
import com.google.android.gms.games.leaderboard.LeaderboardScore
import com.google.android.gms.games.leaderboard.LeaderboardVariant
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Reads the Play Games leaderboard without avatars. The games_services plugin loads every player's avatar
 * one after another before it answers, which can take many seconds or never finish; here the rows come back
 * as soon as Play Games has them, with the real error code when it refuses.
 */
class MainActivity : FlutterActivity() {
    private var voice: Voice? = null

    /**
     * Turns the screen for the ride and back. The call to Android returns only when Android has done its part of the
     * turn, which takes seconds on a slow phone, so it is made here and not on the main thread, where the game runs
     * (Flutter's own call is made there). One thread, so the requests keep their order.
     */
    private val screenThread = HandlerThread("screen").apply { start() }
    private val screenHandler = Handler(screenThread.looper)

    override fun onCreate(savedInstanceState: Bundle?) {
        // Play Games v2 must be initialized before any sign-in or leaderboard call (the games_services plugin
        // does not do it); it also starts Google's automatic sign-in at launch.
        PlayGamesSdk.initialize(this)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        voice = Voice(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "trainswitcher/screen")
            .setMethodCallHandler { call, result ->
                if (call.method != "orientation") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                // the same two values Flutter uses for "landscape, either way up" and "portrait"
                val wanted = if (call.arguments == true) {
                    ActivityInfo.SCREEN_ORIENTATION_USER_LANDSCAPE
                } else {
                    ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
                }
                screenHandler.post {
                    try {
                        requestedOrientation = wanted
                    } catch (_: Exception) {
                        // a window that cannot turn stays as it is; the game waits a moment and starts anyway
                    }
                    runOnUiThread { result.success(null) }
                }
            }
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
    }

    override fun onDestroy() {
        screenThread.quitSafely()
        super.onDestroy()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        voice?.close()
        voice = null
        super.cleanUpFlutterEngine(flutterEngine)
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
