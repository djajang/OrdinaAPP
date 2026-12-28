import 'package:intl/intl.dart';

class OrdinaFormatters {
  OrdinaFormatters._();

  static const List<String> _daysId = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _daysShortId = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _monthsId = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _monthsShortId = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String dayName(int weekday) => _daysId[(weekday - 1).clamp(0, 6)];
  static String dayShort(int weekday) => _daysShortId[(weekday - 1).clamp(0, 6)];
  static String monthName(int month) => _monthsId[(month - 1).clamp(0, 11)];
  static String monthShort(int month) => _monthsShortId[(month - 1).clamp(0, 11)];

  static String formatNumber(num value) {
    final absVal = value.abs().round();
    final formatted = NumberFormat('#,###', 'en_US')
        .format(absVal)
        .replaceAll(',', '.');
    return value < 0 ? '-$formatted' : formatted;
  }

  static String formatRupiah(num value, {bool withSign = false}) {
    final prefix = withSign
        ? (value > 0
            ? '+Rp '
            : value < 0
                ? '-Rp '
                : 'Rp ')
        : (value < 0 ? '-Rp ' : 'Rp ');
    return '$prefix${formatNumber(value.abs())}';
  }

  static String formatCompactRupiah(num value, {bool withSign = false}) {
    final abs = value.abs();
    final sign = withSign
        ? (value > 0
            ? '+'
            : value < 0
                ? '-'
                : '')
        : (value < 0 ? '-' : '');
    if (abs >= 1000000) {
      final jt = abs / 1000000;
      String str = jt.toStringAsFixed(jt % 1 == 0 ? 0 : 2);
      if (str.contains('.')) {
        str = str.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
      }
      return '${sign}Rp ${str.replaceAll('.', ',')} jt';
    }
    if (abs >= 100000) {
      final rb = (abs / 1000).round();
      return '${sign}Rp $rb rb';
    }
    return '${sign}Rp ${formatNumber(abs)}';
  }

  static int parseRupiahInput(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  static String formatFullDate(DateTime dt) {
    return '${dayName(dt.weekday)}, ${dt.day} ${monthName(dt.month)} ${dt.year}';
  }

  static String formatDateLong(DateTime dt) {
    return '${dt.day} ${monthName(dt.month)} ${dt.year}';
  }

  static String formatDateShort(DateTime dt) {
    return '${dt.day} ${monthShort(dt.month)} ${dt.year}';
  }

  static String formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatRelativeDateTime(DateTime dt, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diffDays = target.difference(today).inDays;
    final timeStr = formatTime(dt);

    if (diffDays == 0) return 'Hari ini • $timeStr';
    if (diffDays == 1) return 'Besok • $timeStr';
    if (diffDays == -1) return 'Kemarin • $timeStr';
    return '${dt.day} ${monthShort(dt.month)} • $timeStr';
  }

  static String formatDateGroupHeading(DateTime dt, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diffDays = target.difference(today).inDays;

    if (diffDays == 0) {
      return 'Hari Ini — ${dt.day} ${monthShort(dt.month)} ${dt.year}';
    }
    if (diffDays == -1) {
      return 'Kemarin — ${dt.day} ${monthShort(dt.month)} ${dt.year}';
    }
    return '${dt.day} ${monthShort(dt.month)} ${dt.year}';
  }

  static String greetingForHour(int hour) {
    if (hour >= 4 && hour < 11) return 'Selamat Pagi';
    if (hour >= 11 && hour < 15) return 'Selamat Siang';
    if (hour >= 15 && hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  static String formatWeekdaysList(List<int> weekdays) {
    if (weekdays.isEmpty) return 'Setiap hari';
    final sorted = [...weekdays]..sort();
    if (sorted.length == 7) return 'Setiap hari';
    if (sorted.length == 2) {
      return '${dayName(sorted[0])} & ${dayName(sorted[1])}';
    }
    return sorted.map(dayShort).join(', ');
  }

  static String formatWeekdaysCompact(List<int> weekdays) {
    if (weekdays.isEmpty) return 'Setiap hari';
    final sorted = [...weekdays]..sort();
    if (sorted.length == 7) return 'Setiap hari';
    if (sorted.length == 2) {
      return '${dayShort(sorted[0])} & ${dayShort(sorted[1])}';
    }
    return sorted.map(dayShort).join(', ');
  }
}
