import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../e-commerce/presentation/pages/products_page.dart';
import '../../../e-commerce/presentation/providers/ecommerce_provider.dart';
import '../../../onboarding/presentation/widgets/next_action_button.dart';
import '../../domain/entities/payment_card_entity.dart';
import '../providers/payment_provider.dart';

class CheckoutPage extends ConsumerWidget {
  const CheckoutPage({super.key});

  static const routeName = '/checkout';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(testCardsProvider);
    final selectedCard = ref.watch(selectedPaymentCardProvider);
    final paymentState = ref.watch(paymentControllerProvider);
    final hasPendingSale = ref
        .read(paymentControllerProvider.notifier)
        .hasPendingSale;
    final total = ref.watch(cartTotalProvider);
    final customer = ref.watch(authControllerProvider).valueOrNull;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const _CheckoutHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                children: [
                  const _Stepper(),
                  const SizedBox(height: 44),
                  const Text(
                    'Choose a payment method',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF24262D),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "You won't be charged until you review the order on the next page",
                    style: TextStyle(
                      fontSize: 17,
                      height: 1.35,
                      color: Color(0xFF7B7E87),
                    ),
                  ),
                  const SizedBox(height: 56),
                  cardsAsync.when(
                    loading: () => const _PaymentLoadingCard(),
                    error: (error, _) => _PaymentErrorCard(
                      onRetry: () => ref.invalidate(testCardsProvider),
                    ),
                    data: (cards) {
                      return _CreditCardMethod(
                        cards: cards,
                        selectedCard: selectedCard,
                      );
                    },
                  ),
                  const SizedBox(height: 26),
                  const _ApplePayMethod(),
                ],
              ),
            ),
            _PaymentFooter(
              isLoading: paymentState.isLoading,
              canPay:
                  hasPendingSale ||
                  (selectedCard != null && customer != null && total > 0),
              label: hasPendingSale ? 'Retry saving sale' : 'Process Payment',
              onPressed: hasPendingSale
                  ? () => _retrySaveSale(context, ref)
                  : () => _processPayment(context, ref, total),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processPayment(
    BuildContext context,
    WidgetRef ref,
    double total,
  ) async {
    final selectedCard = ref.read(selectedPaymentCardProvider);
    if (selectedCard == null) return;

    final customer = ref.read(authControllerProvider).valueOrNull;
    final cartItems = ref.read(cartProvider);
    if (customer == null || cartItems.isEmpty) return;

    final result = await ref
        .read(paymentControllerProvider.notifier)
        .process(
          amount: total,
          card: selectedCard,
          customer: customer,
          cartItems: List.unmodifiable(cartItems),
        );

    if (!context.mounted) return;

    if (result == null) {
      final paymentAccepted = ref
          .read(paymentControllerProvider.notifier)
          .hasPendingSale;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            paymentAccepted
                ? 'Payment accepted, but the sale could not be saved. Retry without paying again.'
                : 'The payment could not be completed. Please try again.',
          ),
        ),
      );
      return;
    }

    if (result.success) {
      _finishCheckout(
        context,
        ref,
        message: result.message,
        backgroundColor: const Color(0xFF16A34A),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDC2626),
        content: Text(result.message),
      ),
    );
  }

  Future<void> _retrySaveSale(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(paymentControllerProvider.notifier)
        .retrySaveSale();

    if (!context.mounted) return;

    if (result != null) {
      _finishCheckout(
        context,
        ref,
        message: 'Payment accepted and sale saved successfully.',
        backgroundColor: const Color(0xFF16A34A),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFFDC2626),
        content: Text(
          'The sale still could not be saved. Please contact support.',
        ),
      ),
    );
  }

  void _finishCheckout(
    BuildContext context,
    WidgetRef ref, {
    required String message,
    required Color backgroundColor,
  }) {
    ref.read(selectedPaymentCardProvider.notifier).state = null;
    ref.read(billingSameAsShippingProvider.notifier).state = true;

    final messenger = ScaffoldMessenger.of(context);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(ProductsPage.routeName);
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(backgroundColor: backgroundColor, content: Text(message)),
      );
  }
}

class _CheckoutHeader extends StatelessWidget {
  const _CheckoutHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
      child: Row(
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              foregroundColor: const Color(0xFF1674EA),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          const Expanded(
            child: Text(
              'Checkout',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: Color(0xFF24262D),
              ),
            ),
          ),
          const SizedBox(width: 58),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _StepItem(label: 'Your bag', completed: true),
        _StepItem(label: 'Shipping', completed: true),
        _StepItem(label: 'Payment', number: '3', active: true),
      ],
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.label,
    this.completed = false,
    this.active = false,
    this.number,
  });

  final String label;
  final bool completed;
  final bool active;
  final String? number;

  @override
  Widget build(BuildContext context) {
    final circleColor = active
        ? const Color(0xFF1674EA)
        : const Color(0xFFBFE0FF);
    final textColor = active
        ? const Color(0xFF24262D)
        : const Color(0xFF979AA4);

    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: circleColor, shape: BoxShape.circle),
          child: Center(
            child: completed
                ? const Icon(Icons.check, color: Color(0xFF1674EA), size: 24)
                : Text(
                    number ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _CreditCardMethod extends ConsumerWidget {
  const _CreditCardMethod({required this.cards, required this.selectedCard});

  final List<PaymentCardEntity> cards;
  final PaymentCardEntity? selectedCard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E2E8)),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const _MethodTitle(label: 'Credit Card', selected: true),
          const SizedBox(height: 28),
          if (cards.isEmpty)
            const Text(
              'No cards available right now.',
              style: TextStyle(color: Color(0xFF7B7E87), fontSize: 15),
            )
          else
            ...cards.map(
              (card) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _PaymentCardTile(
                  card: card,
                  isSelected: selectedCard?.cardNumber == card.cardNumber,
                  onTap: () {
                    ref.read(selectedPaymentCardProvider.notifier).state = card;
                  },
                ),
              ),
            ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add, size: 24),
            label: const Text('Add new card'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF1674EA),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 28),
          const _BillingSameCheckbox(),
        ],
      ),
    );
  }
}

class _MethodTitle extends StatelessWidget {
  const _MethodTitle({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF1674EA) : Colors.white,
            shape: BoxShape.circle,
            border: selected
                ? null
                : Border.all(color: const Color(0xFFC8CBD3), width: 2),
          ),
          child: selected
              ? const Center(
                  child: CircleAvatar(radius: 5, backgroundColor: Colors.white),
                )
              : null,
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Color(0xFF7B7E87),
          ),
        ),
      ],
    );
  }
}

class _PaymentCardTile extends StatelessWidget {
  const _PaymentCardTile({
    required this.card,
    required this.isSelected,
    required this.onTap,
  });

  final PaymentCardEntity card;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F1FF) : Colors.white,
          border: Border.all(color: const Color(0xFFDDE0E6)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.network.isEmpty ? 'Credit Card' : card.network,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Color(0xFF24262D),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    card.maskedNumber,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF8B8E98),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check, color: Color(0xFF1674EA), size: 28),
          ],
        ),
      ),
    );
  }
}

class _BillingSameCheckbox extends ConsumerWidget {
  const _BillingSameCheckbox();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checked = ref.watch(billingSameAsShippingProvider);
    return InkWell(
      onTap: () {
        ref.read(billingSameAsShippingProvider.notifier).state = !checked;
      },
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: checked ? const Color(0xFF1674EA) : Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: checked
                  ? null
                  : Border.all(color: const Color(0xFFC8CBD3), width: 2),
            ),
            child: checked
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              'My billing address is the same as my shipping address',
              style: TextStyle(
                fontSize: 16,
                height: 1.2,
                color: Color(0xFF8B8E98),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplePayMethod extends StatelessWidget {
  const _ApplePayMethod();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E2E8)),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const _MethodTitle(label: 'Apple Pay', selected: false),
    );
  }
}

class _PaymentFooter extends StatelessWidget {
  const _PaymentFooter({
    required this.isLoading,
    required this.canPay,
    required this.label,
    required this.onPressed,
  });

  final bool isLoading;
  final bool canPay;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
      child: NextActionButton(
        onPressed: canPay ? onPressed : null,
        label: label,
        backgroundColor: const Color(0xFF1674EA),
        disabledBackgroundColor: const Color(0xFFBBD8FA),
        isLoading: isLoading,
      ),
    );
  }
}

class _PaymentLoadingCard extends StatelessWidget {
  const _PaymentLoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E2E8)),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: Color(0xFF1674EA)),
      ),
    );
  }
}

class _PaymentErrorCard extends StatelessWidget {
  const _PaymentErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E2E8)),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const Text(
            'We could not load your cards.',
            style: TextStyle(
              color: Color(0xFF24262D),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
