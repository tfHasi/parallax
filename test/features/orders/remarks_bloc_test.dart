import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax/features/orders/bloc/remarks_bloc.dart';
import 'package:parallax/features/orders/bloc/remarks_event.dart';
import 'package:parallax/features/orders/bloc/remarks_state.dart';
import 'package:parallax/features/orders/data/orders_repository.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  late _MockDio dio;
  late OrdersRepository repository;

  setUp(() {
    dio = _MockDio();
    repository = OrdersRepository(dio);
  });

  blocTest<RemarksBloc, RemarksState>(
    'returns the submitted remark instead of mock response values',
    build: () {
      when(
        () => dio.post<dynamic>(
          '/orders/order-1/remarks',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/orders/order-1/remarks'),
          data: {
            'remarkedBy': 'Backend User',
            'remark': 'Stock sold out',
            'date': '08/06/2023 20:28',
          },
        ),
      );
      return RemarksBloc(repository);
    },
    act: (bloc) =>
        bloc.add(const AddRemarkRequested('order-1', 'Called customer')),
    expect: () => [
      isA<RemarkAdding>(),
      isA<RemarkAdded>()
          .having(
            (state) => state.remark.remarkedBy,
            'remarkedBy',
            'TestMerchant',
          )
          .having((state) => state.remark.remark, 'remark', 'Called customer')
          .having(
            (state) =>
                RegExp(r'^\d{2}/\d{2}/\d{4} \d{2}:\d{2}$')
                    .hasMatch(state.remark.date),
            'mock-format date',
            isTrue,
          ),
    ],
    verify: (_) {
      final requestData =
          verify(
                () => dio.post<dynamic>(
                  '/orders/order-1/remarks',
                  data: captureAny(named: 'data'),
                ),
              ).captured.single
              as Map<String, dynamic>;
      expect(requestData['remark'], 'Called customer');
      expect(requestData['remarkedBy'], 'TestMerchant');
      expect(
        requestData['date'],
        matches(RegExp(r'^\d{2}/\d{2}/\d{4} \d{2}:\d{2}$')),
      );
    },
  );

  blocTest<RemarksBloc, RemarksState>(
    'emits a friendly failure when the request fails',
    build: () {
      when(
        () => dio.post<dynamic>(
          '/orders/order-1/remarks',
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/orders/order-1/remarks'),
        ),
      );
      return RemarksBloc(repository);
    },
    act: (bloc) =>
        bloc.add(const AddRemarkRequested('order-1', 'Called customer')),
    expect: () => [
      isA<RemarkAdding>(),
      isA<RemarkFailure>().having(
        (state) => state.message,
        'message',
        'Could not add the remark. Please try again.',
      ),
    ],
  );

  blocTest<RemarksBloc, RemarksState>(
    'ignores empty remark text',
    build: () => RemarksBloc(repository),
    act: (bloc) => bloc.add(const AddRemarkRequested('order-1', '  ')),
    expect: () => [],
  );
}
