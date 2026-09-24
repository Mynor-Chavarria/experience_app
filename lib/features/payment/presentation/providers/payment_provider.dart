import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../../auth/domain/entities/auth_user_entity.dart';
import '../../../e-commerce/domain/entities/cart_item_entity.dart';
import '../../../e-commerce/presentation/providers/ecommerce_provider.dart';
import '../../data/datasources/payment_remote_datasource.dart';
import '../../data/datasources/sales_firestore_datasource.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../data/repositories/sales_repository_impl.dart';
import '../../domain/entities/payment_card_entity.dart';
import '../../domain/entities/payment_result_entity.dart';
import '../../domain/entities/sale_entity.dart';
import '../../domain/repositories/payment_repository.dart';
import '../../domain/repositories/sales_repository.dart';
import '../../domain/usecases/get_test_cards_usecase.dart';
import '../../domain/usecases/process_payment_usecase.dart';
import '../../domain/usecases/save_sale_usecase.dart';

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

final salesFirestoreDatasourceProvider = Provider<SalesFirestoreDatasource>(
  (ref) => SalesFirestoreDatasourceImpl(ref.watch(firestoreProvider)),
);

final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => SalesRepositoryImpl(ref.watch(salesFirestoreDatasourceProvider)),
);

final saveSaleUsecaseProvider = Provider<SaveSaleUsecase>(
  (ref) => SaveSaleUsecase(ref.watch(salesRepositoryProvider)),
);

final testCardsProvider = FutureProvider<List<PaymentCardEntity>>(
  (ref) => ref.watch(getTestCardsUsecaseProvider)(),
);

final selectedPaymentCardProvider = StateProvider<PaymentCardEntity?>(
  (_) => null,
);

final billingSameAsShippingProvider = StateProvider<bool>((_) => true);

class PaymentController extends AsyncNotifier<PaymentResultEntity?> {
  SaleEntity? _pendingSale;
  PaymentResultEntity? _acceptedPayment;

  bool get hasPendingSale => _pendingSale != null;

  @override
  PaymentResultEntity? build() => null;

  Future<PaymentResultEntity?> process({
    required double amount,
    required PaymentCardEntity card,
    required AuthUserEntity customer,
    required List<CartItemEntity> cartItems,
  }) async {
    if (_pendingSale != null) return null;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(processPaymentUsecaseProvider)(
        amount: amount,
        cardNumber: card.cardNumber,
        currency: 'GTQ',
      );

      if (result.success) {
        _acceptedPayment = result;
        _pendingSale = SaleEntity(
          customerId: customer.id,
          customerName: customer.name,
          customerEmail: customer.email,
          items: cartItems
              .map(
                (item) => SaleItemEntity(
                  productId: item.product.id,
                  name: item.product.name,
                  image: item.product.image,
                  unitPrice: item.product.price,
                  quantity: item.quantity,
                  colorName: item.colorName,
                  size: item.size,
                ),
              )
              .toList(growable: false),
          total: amount,
          currency: result.currency,
          paymentStatus: result.status,
          transactionId: result.transactionId,
          cardLast4: result.cardLast4,
          paidAt: result.timestamp,
        );
        await ref.read(saveSaleUsecaseProvider)(_pendingSale!);
        _pendingSale = null;
        ref.read(cartProvider.notifier).clear();
      }

      return result;
    });
    return state.valueOrNull;
  }

  Future<PaymentResultEntity?> retrySaveSale() async {
    final sale = _pendingSale;
    final result = _acceptedPayment;
    if (sale == null || result == null) return null;

    state = const AsyncLoading();
    final saveResult = await AsyncValue.guard(
      () => ref.read(saveSaleUsecaseProvider)(sale),
    );

    if (saveResult.hasError) {
      state = AsyncError(saveResult.error!, saveResult.stackTrace!);
      return null;
    }

    _pendingSale = null;
    ref.read(cartProvider.notifier).clear();
    state = AsyncData(result);
    return result;
  }
}

final paymentControllerProvider =
    AsyncNotifierProvider<PaymentController, PaymentResultEntity?>(
      PaymentController.new,
    );
