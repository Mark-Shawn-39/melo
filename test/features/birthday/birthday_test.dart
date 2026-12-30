import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melo/features/birthday/birthday_artwork.dart';
import 'package:melo/features/birthday/birthday_utils.dart';

void main() {
  test('仅在生日当天显示本次周岁，跨年后按新生日更新', () {
    const birthday = '2007-01-01';
    expect(birthdayAgeToday(birthday, now: DateTime(2025, 12, 31)), isNull);
    expect(birthdayAgeToday(birthday, now: DateTime(2026, 1, 1)), 19);
    expect(birthdayAgeToday(birthday, now: DateTime(2026, 1, 2)), isNull);
    expect(birthdayAgeToday(birthday, now: DateTime(2027, 1, 1)), 20);
  });

  test('闰日生日在平年提前到 2 月 28 日庆祝，闰年仍在 29 日', () {
    const birthday = '2000-02-29';
    expect(birthdayAgeToday(birthday, now: DateTime(2026, 2, 28)), 26);
    expect(birthdayAgeToday(birthday, now: DateTime(2026, 3, 1)), isNull);
    expect(birthdayAgeToday(birthday, now: DateTime(2028, 2, 28)), isNull);
    expect(birthdayAgeToday(birthday, now: DateTime(2028, 2, 29)), 28);
  });

  test('空值、非法日期及超出账号允许范围的日期不能触发生日彩蛋', () {
    final today = DateTime(2026, 2, 28);
    for (final value in [null, '', '2001-02-29', '1899-02-28', '2027-02-28']) {
      expect(birthdayAgeToday(value, now: today), isNull);
      expect(isBirthdayToday(value, now: today), isFalse);
    }
    expect(birthdayAgeToday('2026-02-28', now: today), 0);
    expect(isBirthdayToday('2026-02-28', now: today), isTrue);
    expect(birthdayAgeToday('1900-02-28', now: today), 126);
  });

  testWidgets('从左到右选取对应的数字蜡烛，保留零和重复数字', (tester) async {
    for (final (age, cells) in [
      (0, [Alignment.topLeft]),
      (18, [const Alignment(-0.5, -1), const Alignment(0.5, 1)]),
      (100, [const Alignment(-0.5, -1), Alignment.topLeft, Alignment.topLeft]),
    ]) {
      await tester.pumpWidget(MaterialApp(home: BirthdayArtwork(age: age)));
      final candles = find.descendant(
        of: find.byType(BirthdayArtwork),
        matching: find.byType(FractionallySizedBox),
      );
      expect(
        tester
            .widgetList<FractionallySizedBox>(candles)
            .map((cell) => cell.alignment),
        orderedEquals(cells),
      );
      expect(tester.takeException(), isNull);
    }
  });
}
