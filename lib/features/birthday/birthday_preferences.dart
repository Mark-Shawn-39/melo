import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'birthday_config.dart';
import 'birthday_utils.dart';

/// 生日彩蛋的本地状态：当天是否已播放生日歌、是否已提示补填生日。
class BirthdayPreferences {
  BirthdayPreferences(this._preferences);

  final SharedPreferencesAsync _preferences;

  static const _songPlayedPrefix = 'birthday_song_played_';
  static const _promptSeenPrefix = 'birthday_prompt_seen_';

  String _songPlayedKey(String userId) => '$_songPlayedPrefix$userId';

  String _promptSeenKey(String userId) =>
      '$_promptSeenPrefix${BirthdayConfig.promptPolicyVersion}_$userId';

  Future<bool> hasPlayedSongToday(String userId, DateTime day) async {
    try {
      final value = await _preferences.getString(_songPlayedKey(userId));
      return value == formatBirthdayValue(day);
    } catch (_) {
      return false;
    }
  }

  Future<void> markSongPlayed(String userId, DateTime day) async {
    try {
      await _preferences.setString(
        _songPlayedKey(userId),
        formatBirthdayValue(day),
      );
    } catch (_) {
      // 记录失败只影响当天是否会重复播放，不阻塞正常使用。
    }
  }

  Future<bool> hasSeenPrompt(String userId) async {
    try {
      return await _preferences.getBool(_promptSeenKey(userId)) ?? false;
    } catch (_) {
      return true;
    }
  }

  Future<void> markPromptSeen(String userId) async {
    try {
      await _preferences.setBool(_promptSeenKey(userId), true);
    } catch (_) {}
  }
}

final birthdayPreferencesProvider = Provider<BirthdayPreferences>(
  (ref) => BirthdayPreferences(SharedPreferencesAsync()),
);
