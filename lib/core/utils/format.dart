/// Formats values as integers below one thousand and compact thousands above.
String compactCount(num count) {
  if (count.abs() < 1000) return count.round().toString();

  final compact = (count / 1000).toStringAsFixed(1);
  final value = compact.endsWith('.0')
      ? compact.substring(0, compact.length - 2)
      : compact;
  return '${value}k';
}

/// Formats a numeric amount with exactly two decimal places.
String formatAmount(num amount) => amount.toStringAsFixed(2);
