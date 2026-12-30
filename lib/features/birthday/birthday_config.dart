import 'package:flutter/material.dart';

/// 生日彩蛋的静态配置：素材路径、歌曲信息与展示时长。
abstract final class BirthdayConfig {
  /// 蛋糕插画与独立的数字蜡烛，播放器使用本地封面。
  static const posterAsset = 'assets/birthday/poster.webp';
  static const candleDigitsAsset = 'assets/birthday/candle_digits.webp';

  /// 海报主底色，用于加载底色与系统导航栏配色，避免进入时白闪。
  static const posterBaseColor = Color(0xFF100C0A);

  /// 生日海报自动停留时长。
  static const posterAutoDismiss = Duration(seconds: 4);

  /// 生日歌曲的音频、封面与逐字歌词均随应用打包在本地，
  /// 可直接替换为自己的素材文件。
  static const songAsset = 'assets/birthday/birthday_song.mp3';
  static const coverAsset = 'assets/birthday/birthday_cover.jpg';

  /// 逐字歌词（QRC 文本，包含逐词时间轴）。
  static const lyricsAsset = 'assets/birthday/birthday_lyrics.qrc';

  /// 歌词的翻译（行级 LRC，用于注入到原始歌词下方）。
  static const translationAsset = 'assets/birthday/birthday_translation.lrc';

  static const songTitle = '生日快乐';
  static const songArtist = 'Melo';
  static const songAlbum = '生日惊喜';
  static const songDuration = Duration(seconds: 9);

  /// 生日补填提示策略版本；递增后会重新提示尚未填写生日的账号。
  static const promptPolicyVersion = 1;
}
