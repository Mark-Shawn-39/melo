import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import '../search/data/search_models.dart';
import 'birthday_config.dart';

/// 生日歌曲在 [SearchSong.extras] 中标记本地音频/封面/歌词的字段名。
///
/// 这些字段会随收藏与收听历史一起持久化，保证之后从歌单或历史里再次播放
/// 时仍直接使用本地音源、封面与歌词，不依赖服务端换取直链。
const birthdayAudioAssetKey = 'audioAsset';
const birthdayLyricsAssetKey = 'lyricsAsset';
const birthdayTranslationAssetKey = 'translationAsset';
const birthdayArtFileUriKey = 'artFileUri';

/// 构造本地打包的生日歌曲。
Future<SearchSong> buildBirthdaySong() async {
  final artFileUri = await _prepareCoverFile();
  return SearchSong(
    id: 'melo-birthday',
    title: BirthdayConfig.songTitle,
    artist: BirthdayConfig.songArtist,
    album: BirthdayConfig.songAlbum,
    duration: BirthdayConfig.songDuration,
    coverUrl: BirthdayConfig.coverAsset,
    extras: {
      birthdayAudioAssetKey: BirthdayConfig.songAsset,
      birthdayLyricsAssetKey: BirthdayConfig.lyricsAsset,
      birthdayTranslationAssetKey: BirthdayConfig.translationAsset,
      birthdayArtFileUriKey: ?artFileUri,
    },
  );
}

Future<String?> _prepareCoverFile() async {
  try {
    // 放在应用支持目录而不是临时目录，避免系统清理或路径变化导致文件失效。
    final directory = await getApplicationSupportDirectory();
    final extension = BirthdayConfig.coverAsset.split('.').last;
    final file = File('${directory.path}/melo_birthday_cover.$extension');
    // 每次构建时覆盖写入，保证随版本更新后的封面资源及时生效。
    final data = await rootBundle.load(BirthdayConfig.coverAsset);
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    return file.uri.toString();
  } catch (_) {
    return null;
  }
}
