import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'birthday_artwork.dart';
import 'birthday_config.dart';

/// 生日当天替代启动页展示的定制海报。
///
/// 每次冷启动都会出现；自动停留一段时间后淡出，也支持点击任意位置提前进入。
class BirthdayPosterPage extends StatefulWidget {
  const BirthdayPosterPage({
    super.key,
    required this.age,
    required this.onFinished,
    this.onArtworkReady,
  });

  final int age;

  /// 海报素材（蛋糕与数字蜡烛）加载完成后触发，用于提前开始播放生日歌曲。
  final VoidCallback? onArtworkReady;

  /// 淡出动画结束后触发。
  final VoidCallback onFinished;

  @override
  State<BirthdayPosterPage> createState() => _BirthdayPosterPageState();
}

class _BirthdayPosterPageState extends State<BirthdayPosterPage> {
  static const _fadeOutDuration = Duration(milliseconds: 420);

  Timer? _autoDismissTimer;
  var _opacity = 1.0;
  var _dismissing = false;
  var _precacheStarted = false;
  var _artworkReady = false;

  @override
  void initState() {
    super.initState();
    _autoDismissTimer = Timer(BirthdayConfig.posterAutoDismiss, _dismiss);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precacheStarted) {
      return;
    }
    _precacheStarted = true;
    unawaited(_precacheArtwork());
  }

  /// 预加载并解码海报素材；解码完成后通知外部开始播放生日歌曲。
  Future<void> _precacheArtwork() async {
    try {
      await Future.wait([
        precacheImage(const AssetImage(BirthdayConfig.posterAsset), context),
        precacheImage(
          const AssetImage(BirthdayConfig.candleDigitsAsset),
          context,
        ),
      ]);
    } catch (_) {
      // 图片加载失败不阻塞生日歌曲播放。
    }
    if (!mounted || _artworkReady) {
      return;
    }
    _artworkReady = true;
    widget.onArtworkReady?.call();
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    super.dispose();
  }

  void _dismiss() {
    if (_dismissing || !mounted) {
      return;
    }
    _dismissing = true;
    _autoDismissTimer?.cancel();
    setState(() => _opacity = 0);
  }

  void _handleFadeEnd() {
    if (_dismissing && _opacity == 0 && mounted) {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = ThemeData.estimateBrightnessForColor(
      BirthdayConfig.posterBaseColor,
    );
    final isDarkBackground = brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDarkBackground
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: brightness,
        systemNavigationBarColor: BirthdayConfig.posterBaseColor,
        systemNavigationBarIconBrightness: isDarkBackground
            ? Brightness.light
            : Brightness.dark,
      ),
      child: AnimatedOpacity(
        opacity: _opacity,
        duration: _fadeOutDuration,
        curve: Curves.easeOut,
        onEnd: _handleFadeEnd,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _dismiss,
          child: ColoredBox(
            color: BirthdayConfig.posterBaseColor,
            child: Stack(
              fit: StackFit.expand,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.scale(
                        scale: 1.04 - 0.04 * value,
                        child: child,
                      ),
                    );
                  },
                  child: BirthdayArtwork(age: widget.age),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    minimum: const EdgeInsets.only(bottom: 28),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 1200),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Opacity(opacity: value * 0.78, child: child);
                      },
                      child: Text(
                        '轻触继续',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: const Color(0xFFFFEBDD),
                              fontSize: 13,
                              letterSpacing: 2,
                            ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
