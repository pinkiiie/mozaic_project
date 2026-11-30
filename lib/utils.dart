String timeAgo(int millis) {
  final d = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(millis));
  if (d.inMinutes < 1) return 'now';
  if (d.inMinutes < 60) return '${d.inMinutes}m';
  if (d.inHours < 24) return '${d.inHours}h';
  return '${d.inDays}d';
}
