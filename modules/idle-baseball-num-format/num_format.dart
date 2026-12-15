import 'dart:math' as math;

/// 방치형 게임은 재화가 1e100 단위까지 자라기 때문에 double 을 그대로 쓰되,
/// 표시 단계에서 접미사 표기로 압축한다.
///
/// 1e3 ~ 1e33 구간은 한국 유저에게 익숙한 서양식 약어(K, M, B, T ...)를 쓰고,
/// 그 이상은 aa, ab, ac ... 형태의 알파벳 표기로 무한 확장한다.
class NumFormat {
  static const List<String> _shortSuffixes = <String>[
    '', // 1e0
    'K', // 1e3
    'M', // 1e6
    'B', // 1e9
    'T', // 1e12
    'Qa', // 1e15
    'Qi', // 1e18
    'Sx', // 1e21
    'Sp', // 1e24
    'Oc', // 1e27
    'No', // 1e30
    'Dc', // 1e33
  ];

  /// 1e36 이상에서 사용하는 알파벳 접미사(aa, ab, ... zz, aaa ...).
  static String _alphaSuffix(int tier) {
    // tier 12 => 'aa'
    var index = tier - _shortSuffixes.length;
    final buffer = <int>[];
    var length = 2;
    var capacity = _pow26(length);
    while (index >= capacity) {
      index -= capacity;
      length += 1;
      capacity = _pow26(length);
    }
    for (var i = 0; i < length; i++) {
      buffer.insert(0, 97 + (index % 26));
      index ~/= 26;
    }
    return String.fromCharCodes(buffer);
  }

  static int _pow26(int length) {
    var result = 1;
    for (var i = 0; i < length; i++) {
      result *= 26;
    }
    return result;
  }

  /// 재화/전투력 등 큰 수치 표기. `12.34K`, `5.67aa` 형태.
  static String compact(num value, {int decimals = 2}) {
    if (value.isNaN) return '0';
    if (value.isInfinite) return value.isNegative ? '-∞' : '∞';
    final negative = value < 0;
    var v = value.abs().toDouble();
    if (v < 1000) {
      final text = v < 10 && v != v.roundToDouble()
          ? v.toStringAsFixed(1)
          : v.round().toString();
      return negative ? '-$text' : text;
    }
    var tier = (math.log(v) / math.ln10 / 3).floor();
    if (tier < 1) tier = 1;
    v /= math.pow(10, tier * 3);
    // 부동소수 오차로 1000.0 이 되는 경우 보정.
    if (v >= 1000) {
      v /= 1000;
      tier += 1;
    }
    final suffix =
        tier < _shortSuffixes.length ? _shortSuffixes[tier] : _alphaSuffix(tier);
    final digits = v >= 100
        ? 0
        : v >= 10
        ? 1
        : decimals;
    final text = '${v.toStringAsFixed(digits)}$suffix';
    return negative ? '-$text' : text;
  }

  /// 1,234,567 형태의 천단위 구분 표기 (작은 수치용).
  static String comma(num value) {
    final negative = value < 0;
    final digits = value.abs().round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return negative ? '-$buffer' : buffer.toString();
  }

  /// 소수점 비율을 백분율로. 0.1234 -> `12.3%`
  static String percent(double ratio, {int decimals = 1}) =>
      '${(ratio * 100).toStringAsFixed(decimals)}%';

  /// 배율 표기. 1.5 -> `x1.50`
  static String multiplier(double value, {int decimals = 2}) =>
      'x${value.toStringAsFixed(decimals)}';

  /// 야구 지표(타율/출루율/방어율)용 소수 표기. 0.3251 -> `.325`
  static String rate3(double value) {
    if (value.isNaN || value.isInfinite) return '.000';
    final text = value.toStringAsFixed(3);
    return text.startsWith('0.') ? text.substring(1) : text;
  }

  /// 방어율(ERA)은 소수 2자리 관례.
  static String era(double value) {
    if (value.isNaN) return '-';
    if (value.isInfinite) return '∞';
    return value.toStringAsFixed(2);
  }

  /// 남은 시간 표기. `2일 03:12:45` / `03:12:45` / `12:45`
  static String duration(Duration d, {bool compactStyle = false}) {
    if (d.isNegative) d = Duration.zero;
    final days = d.inDays;
    final hours = d.inHours % 24;
    final minutes = d.inMinutes % 60;
    final seconds = d.inSeconds % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    if (compactStyle) {
      if (days > 0) return '$days일 $hours시간';
      if (hours > 0) return '$hours시간 $minutes분';
      if (minutes > 0) return '$minutes분 $seconds초';
      return '$seconds초';
    }
    if (days > 0) return '$days일 ${two(hours)}:${two(minutes)}:${two(seconds)}';
    if (hours > 0) return '${two(hours)}:${two(minutes)}:${two(seconds)}';
    return '${two(minutes)}:${two(seconds)}';
  }

  /// 부호를 항상 붙이는 표기. +12 / -5
  static String signed(num value, {bool compactValue = false}) {
    final text = compactValue ? compact(value.abs()) : comma(value.abs());
    return value < 0 ? '-$text' : '+$text';
  }

  /// 로마 숫자(스테이지/티어 표기용).
  static String roman(int number) {
    if (number <= 0) return '0';
    const values = <int>[1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
    const symbols = <String>[
      'M',
      'CM',
      'D',
      'CD',
      'C',
      'XC',
      'L',
      'XL',
      'X',
      'IX',
      'V',
      'IV',
      'I',
    ];
    final buffer = StringBuffer();
    var remaining = number;
    for (var i = 0; i < values.length; i++) {
      while (remaining >= values[i]) {
        buffer.write(symbols[i]);
        remaining -= values[i];
      }
    }
    return buffer.toString();
  }
}
