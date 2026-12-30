final RegExp _birthdayPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// 解析服务端返回的 `YYYY-MM-DD` 生日；非法或为空时返回 null。
DateTime? parseBirthday(String? value) {
  if (value == null) {
    return null;
  }
  final match = _birthdayPattern.firstMatch(value.trim());
  if (match == null) {
    return null;
  }
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final parsed = DateTime(year, month, day);
  if (parsed.year != year || parsed.month != month || parsed.day != day) {
    return null;
  }
  return parsed;
}

/// 格式化为服务端与本地缓存使用的 `YYYY-MM-DD`。
String formatBirthdayValue(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

/// 账号页展示用的生日文案。
String formatBirthdayDisplay(String? value) {
  final birthday = parseBirthday(value);
  if (birthday == null) {
    return '未填写';
  }
  return '${birthday.year}年${birthday.month}月${birthday.day}日';
}

/// 判断 [now] 是否为 [birthday] 的生日（只比较月日）。
///
/// 2 月 29 日在平年按 2 月 28 日庆祝。
bool isBirthdayOn(DateTime? birthday, DateTime now) {
  if (birthday == null) {
    return false;
  }
  if (birthday.month == 2 && birthday.day == 29 && !_isLeapYear(now.year)) {
    return now.month == 2 && now.day == 28;
  }
  return now.month == birthday.month && now.day == birthday.day;
}

/// 今天过生日才返回本次庆祝的周岁，闰日沿用 [isBirthdayOn] 的规则。
int? birthdayAgeToday(String? birthdayValue, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final birthday = parseBirthday(birthdayValue);
  if (birthday == null ||
      birthday.year < 1900 ||
      birthday.year > today.year ||
      !isBirthdayOn(birthday, today)) {
    return null;
  }
  return today.year - birthday.year;
}

/// 歌曲和海报使用同一个生日判定，0 岁也是有效结果。
bool isBirthdayToday(String? birthdayValue, {DateTime? now}) {
  return birthdayAgeToday(birthdayValue, now: now) != null;
}

bool _isLeapYear(int year) {
  return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
}
