import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax/features/dashboard/data/dashboard_repository.dart';
import 'package:parallax/features/dashboard/data/status_stat_model.dart';

/// Mocks Dio responses for repository tests.
class _MockDio extends Mock implements Dio {}

void main() {
  test('StatusStat defaults missing and null values safely', () {
    final stat = StatusStat.fromJson({
      'status': null,
      'orders': null,
      'deliveryCharge': null,
      'ratio': null,
    });

    expect(stat.status, '');
    expect(stat.orders, 0);
    expect(stat.deliveryCharge, 0);
    expect(stat.ratio, 0);
  });

  test('getStatusStats parses the status-statistics response', () async {
    final dio = _MockDio();
    when(() => dio.get<dynamic>('/status-statistics')).thenAnswer(
      (_) async => Response<dynamic>(
        requestOptions: RequestOptions(path: '/status-statistics'),
        data: [
          {
            'status': 'Pending',
            'orders': 12,
            'deliveryCharge': 50371.5,
            'ratio': 25,
          },
        ],
      ),
    );

    final stats = await DashboardRepository(dio).getStatusStats();

    expect(stats, hasLength(1));
    expect(stats.single.status, 'Pending');
    expect(stats.single.orders, 12);
    expect(stats.single.deliveryCharge, 50371.5);
    expect(stats.single.ratio, 25);
    verify(() => dio.get<dynamic>('/status-statistics')).called(1);
  });

  test(
    'getStatusStats converts malformed response JSON to friendly failure',
    () {
      final dio = _MockDio();
      when(() => dio.get<dynamic>('/status-statistics')).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/status-statistics'),
          data: '{invalid',
        ),
      );

      expect(
        DashboardRepository(dio).getStatusStats(),
        throwsA(isA<DashboardException>()),
      );
    },
  );
}
