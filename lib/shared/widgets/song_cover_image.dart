import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/network/http_headers.dart';

/// 判断封面地址是否指向打包在应用内的本地资源（如生日彩蛋封面）。
bool isAssetCoverUrl(String url) => url.startsWith('assets/');

/// 统一歌曲封面加载：本地资源走 [Image.asset]，在线封面走 [CachedNetworkImage]。
class SongCoverImage extends StatelessWidget {
  const SongCoverImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.memCacheWidth,
    this.fadeInDuration = const Duration(milliseconds: 150),
    this.placeholderBuilder,
    this.errorBuilder,
    this.httpHeaders,
  });

  final String url;
  final BoxFit fit;
  final int? memCacheWidth;
  final Duration fadeInDuration;
  final WidgetBuilder? placeholderBuilder;
  final WidgetBuilder? errorBuilder;
  final Map<String, String>? httpHeaders;

  @override
  Widget build(BuildContext context) {
    if (isAssetCoverUrl(url)) {
      return Image.asset(
        url,
        fit: fit,
        cacheWidth: memCacheWidth,
        errorBuilder: (context, error, stackTrace) =>
            errorBuilder?.call(context) ?? const SizedBox.shrink(),
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      httpHeaders: httpHeaders ?? coverImageHeaders,
      fit: fit,
      memCacheWidth: memCacheWidth,
      fadeInDuration: fadeInDuration,
      placeholder: placeholderBuilder == null
          ? null
          : (context, _) => placeholderBuilder!(context),
      errorWidget: errorBuilder == null
          ? null
          : (context, _, _) => errorBuilder!(context),
    );
  }
}
