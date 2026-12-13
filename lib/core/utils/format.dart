/// Formats large integer counts using a compact thousands suffix.
String compactCount(int count) {
  if (count.abs() < 1000) return count.toString();

  final compact = (count / 1000).toStringAsFixed(1);
  final value = compact.endsWith('.0')
      ? compact.substring(0, compact.length - 2)
      : compact;
  return '${value}k';
}
