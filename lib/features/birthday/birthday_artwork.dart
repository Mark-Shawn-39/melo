import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'birthday_config.dart';

/// 文字独立排版，蛋糕和蜡烛共用一套坐标，切换横竖屏时不会错位。
class BirthdayArtwork extends StatelessWidget {
  const BirthdayArtwork({super.key, required this.age});

  final int age;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final heading = FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '生日快乐',
            style: theme.displayMedium?.copyWith(
              fontFamily: 'Yozai',
              color: const Color(0xFFFFEDDA),
              fontSize: 54,
              height: 1.2,
              letterSpacing: 6,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'HAPPY BIRTHDAY',
            style: theme.labelMedium?.copyWith(
              color: const Color(0xFFEAC099),
              letterSpacing: 3.8,
            ),
          ),
        ],
      ),
    );
    final message = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        'Melo · 今天为你准备了一点小惊喜',
        style: theme.bodyMedium?.copyWith(
          color: const Color(0xFFF4DCCC),
          letterSpacing: 1,
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final cake = _BirthdayCake(age: age);
        if (size.aspectRatio >= 1.25) {
          return Row(
            children: [
              Expanded(
                flex: 4,
                child: SafeArea(
                  right: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: heading),
                        const SizedBox(height: 32),
                        message,
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(flex: 6, child: cake),
            ],
          );
        }
        final side = math.min(size.width, size.height * 0.8);
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.square(dimension: side, child: cake),
            // 照片上方约 16% 是暗部，下方约 26% 是蛋糕侧面。
            Positioned(
              top: 0,
              bottom: size.height / 2 + side * 0.36,
              width: side * 0.78,
              child: SafeArea(bottom: false, child: heading),
            ),
            Positioned(
              top: size.height / 2 + side * 0.25,
              bottom: 0,
              width: side * 0.8,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 60),
                child: message,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BirthdayCake extends StatelessWidget {
  const _BirthdayCake({required this.age});

  final int age;

  // 透明端保留和背景相同的 RGB，避免照片四角叠色时出现暗框。
  static const _fade = [
    BirthdayConfig.posterBaseColor,
    Color(0x00100C0A),
    Color(0x00100C0A),
    BirthdayConfig.posterBaseColor,
  ];

  @override
  Widget build(BuildContext context) {
    final digits = age.toString();
    // 基于 1254×1254 的原图坐标，把蜡烛插在前后两排字母之间。
    // 两位数稍靠右，以避开前排 L 的火焰。三位数则缩小后居中。
    final width = digits.length > 2 ? 102.0 : 120.0;
    final center = digits.length == 2 ? 643.0 : 627.0;
    final spacing = width * 0.86;
    final first = center - (digits.length - 1) * spacing / 2;
    return Semantics(
      image: true,
      label: '生日蛋糕，$age 岁',
      excludeSemantics: true,
      child: FittedBox(
        child: SizedBox.square(
          dimension: 1254,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                BirthdayConfig.posterAsset,
                filterQuality: FilterQuality.high,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: _fade,
                    stops: [0.02, 0.15, 0.79, 0.98],
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _fade,
                    stops: [0.01, 0.12, 0.88, 0.99],
                  ),
                ),
              ),
              for (var i = 0; i < digits.length; i++)
                Positioned(
                  left: first + i * spacing - width / 2,
                  top: (digits.length > 2 ? 570 : 583) - width * 1.86,
                  width: width,
                  height: width * 2,
                  child: Transform.rotate(
                    angle: i.isEven ? -0.04 : 0.035,
                    alignment: Alignment.bottomCenter,
                    child: _Candle(digit: int.parse(digits[i])),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 透明图集按两行、每行五个数字排列。所有蜡烛复用同一张缓存图片。
class _Candle extends StatelessWidget {
  const _Candle({required this.digit});

  final int digit;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 火焰的光晕和烛签落在奶油上的阴影。
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.58),
              radius: 0.41,
              colors: [Color(0xBCFF994B), Color(0x00FF7228)],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Transform.scale(
            scaleY: 0.33,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0xBB421A0C), Color(0x00421A0C)],
                ),
              ),
              child: SizedBox.square(dimension: 34),
            ),
          ),
        ),
        ClipRect(
          child: FractionallySizedBox(
            widthFactor: 5,
            heightFactor: 2,
            alignment: Alignment((digit % 5) / 2 - 1, digit < 5 ? -1 : 1),
            child: Image.asset(
              BirthdayConfig.candleDigitsAsset,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ],
    );
  }
}
