import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/payment_remote_datasource.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../domain/entities/payment_card_entity.dart';
import '../../domain/entities/payment_result_entity.dart';
import '../../domain/repositories/payment_repository.dart';
import '../../domain/usecases/get_test_cards_usecase.dart';
import '../../domain/usecases/process_payment_usecase.dart';

final paymentDioProvider = Provider<Dio>((_) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
      headers: const {'Content-Type': 'application/json'},
    ),
  );
});

final paymentRemoteDatasourceProvider = Provider<PaymentRemoteDatasource>(
  (ref) => PaymentRemoteDatasourceImpl(ref.watch(paymentDioProvider)),
);

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => PaymentRepositoryImpl(ref.watch(paymentRemoteDatasourceProvider)),
);

final getTestCardsUsecaseProvider = Provider<GetTestCardsUsecase>(
  (ref) => GetTestCardsUsecase(ref.watch(paymentRepositoryProvider)),
);

final processPaymentUsecaseProvider = Provider<ProcessPaymentUsecase>(
  (ref) => ProcessPaymentUsecase(ref.watch(paymentRepositoryProvider)),
);

final testCardsProvider = FutureProvider<List<PaymentCardEntity>>(
  (ref) => ref.watch(getTestCardsUsecaseProvider)(),
);

final selectedPaymentCardProvider = StateProvider<PaymentCardEntity?>(
  (_) => null,
);

final billingSameAsShippingProvider = StateProvider<bool>((_) => true);

class PaymentController extends AsyncNotifier<PaymentResultEntity?> {
  @override
  PaymentResultEntity? build() => null;

  Future<PaymentResultEntity?> process({
    required double amount,
    required PaymentCardEntity card,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(processPaymentUsecaseProvider)(
        amount: amount,
        cardNumber: card.cardNumber,
      ),
    );
    return state.valueOrNull;
  }
}

final paymentControllerProvider =
    AsyncNotifierProvider<PaymentController, PaymentResultEntity?>(
      PaymentController.new,
    );
