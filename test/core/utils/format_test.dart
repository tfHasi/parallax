import 'package:flutter_test/flutter_test.dart';
import 'package:parallax/core/utils/format.dart';

void main() {
  test('compactCount formats small and large numeric values', () {
    expect(compactCount(678), '678');
    expect(compactCount(3100), '3.1k');
    expect(compactCount(234100), '234.1k');
    expect(compactCount(678700.0), '678.7k');
    expect(compactCount(1000), '1k');
  });

  test('formatAmount preserves exactly two decimal places', () {
    expect(formatAmount(50371.5), '50371.50');
    expect(formatAmount(0), '0.00');
  });
}
