import 'package:flutter/foundation.dart';
import 'package:games_services/games_services.dart' as gservices;

import '../core/platform_utils.dart';

class LeaderboardService {
  // 리더보드 ID (Google Play Console에서 생성한 리더보드 ID)
  static const String leaderboardTotalTaps = 'CgklqcnY7pOQEAIQAW'; // Total Taps
  static const String leaderboardTreeLevel = 'CgklqcnY7pOQEAIQBA'; // Tree Level
  static const String leaderboardTotalEssence = 'CgklqcnY7pOQEAIQBQ'; // Total Essence

  /// 리더보드에 점수 제출
  static Future<bool> submitScore({
    required String leaderboardId,
    required int score,
  }) async {
    if (!PlatformUtils.supportsGamesServices) {
      if (kDebugMode) {
        debugPrint('Leaderboard: Not supported on this platform');
      }
      return false;
    }

    try {
      final isSignedIn = await gservices.GamesServices.isSignedIn;
      if (!isSignedIn) {
        if (kDebugMode) {
          debugPrint('Leaderboard: Not signed in');
        }
        return false;
      }

      await gservices.GamesServices.submitScore(
        score: gservices.Score(
          androidLeaderboardID: leaderboardId,
          value: score,
        ),
      );

      if (kDebugMode) {
        debugPrint('Leaderboard: Score submitted successfully - $leaderboardId: $score');
      }
      return true;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Leaderboard: Failed to submit score: $error');
      }
      return false;
    }
  }

  /// 리더보드 UI 표시
  static Future<void> showLeaderboard(String leaderboardId) async {
    if (!PlatformUtils.supportsGamesServices) {
      if (kDebugMode) {
        debugPrint('Leaderboard: Not supported on this platform');
      }
      return;
    }

    try {
      final isSignedIn = await gservices.GamesServices.isSignedIn;
      if (!isSignedIn) {
        if (kDebugMode) {
          debugPrint('Leaderboard: Not signed in, attempting sign in');
        }
        await gservices.GamesServices.signIn();
      }

      await gservices.GamesServices.showLeaderboards(
        androidLeaderboardID: leaderboardId,
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Leaderboard: Failed to show leaderboard: $error');
      }
    }
  }

  /// 모든 리더보드 UI 표시
  static Future<void> showAllLeaderboards() async {
    if (!PlatformUtils.supportsGamesServices) {
      if (kDebugMode) {
        debugPrint('Leaderboard: Not supported on this platform');
      }
      return;
    }

    try {
      final isSignedIn = await gservices.GamesServices.isSignedIn;
      if (!isSignedIn) {
        if (kDebugMode) {
          debugPrint('Leaderboard: Not signed in, attempting sign in');
        }
        await gservices.GamesServices.signIn();
      }

      await gservices.GamesServices.showLeaderboards();
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Leaderboard: Failed to show leaderboards: $error');
      }
    }
  }
}

