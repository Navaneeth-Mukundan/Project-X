/// IST = UTC+5:30 (no DST), so no tz package needed.
DateTime toIst(DateTime t) =>
    t.toUtc().add(const Duration(hours: 5, minutes: 30));

String formatTimeIst(DateTime t) {
  final d = toIst(t);
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h12:$m ${d.hour < 12 ? 'AM' : 'PM'}';
}

String timeAgo(DateTime t, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).toUtc().difference(t.toUtc());
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

/// 1234567.5 -> "₹12,34,567.50" (Indian grouping).
String formatInr(double v, {int decimals = 2}) {
  final neg = v < 0;
  final parts = v.abs().toStringAsFixed(decimals).split('.');
  final s = parts[0];
  String grouped;
  if (s.length <= 3) {
    grouped = s;
  } else {
    final head = s.substring(0, s.length - 3);
    final tail = s.substring(s.length - 3);
    grouped = '${head.replaceAllMapped(RegExp(r'(\d)(?=(\d\d)+$)'), (m) => '${m[1]},')},$tail';
  }
  return '${neg ? '−' : ''}₹$grouped${decimals > 0 ? '.${parts[1]}' : ''}';
}

String formatPct(double v, {bool sign = true}) {
  final s = v.abs().toStringAsFixed(2);
  if (!sign) return '$s%';
  return '${v < 0 ? '−' : '+'}$s%';
}
