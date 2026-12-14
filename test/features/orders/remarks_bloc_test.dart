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
    'posts a remark and emits the parsed response',
    build: () {
      when(
        () => dio.post<dynamic>(
          '/orders/order-1/remarks',
          data: {'text': 'Called customer'},
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/orders/order-1/remarks'),
          data: {'text': 'Called customer', 'date': '2026-12-14'},
        ),
      );
      return RemarksBloc(repository);
    },
    act: (bloc) =>
        bloc.add(const AddRemarkRequested('order-1', 'Called customer')),
    expect: () => [
      isA<RemarkAdding>(),
      isA<RemarkAdded>()
          .having((state) => state.remark.text, 'text', 'Called customer')
          .having((state) => state.remark.date, 'date', '2026-12-14'),
    ],
    verify: (_) {
      verify(
        () => dio.post<dynamic>(
          '/orders/order-1/remarks',
          data: {'text': 'Called customer'},
        ),
      ).called(1);
    },
  );

  blocTest<RemarksBloc, RemarksState>(
    'emits a friendly failure when the request fails',
    build: () {
      when(
        () => dio.post<dynamic>(
          '/orders/order-1/remarks',
          data: {'text': 'Called customer'},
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
