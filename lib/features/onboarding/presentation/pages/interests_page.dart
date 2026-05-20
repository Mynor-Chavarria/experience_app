import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../e-commerce/presentation/pages/products_page.dart';
import '../providers/interests_provider.dart';
import '../widgets/interest_tile.dart';
import '../widgets/next_action_button.dart';

class InterestsPage extends ConsumerWidget {
  const InterestsPage({super.key});

  static const routeName = '/interests';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interests = ref.watch(interestsNotifierProvider);
    final notifier = ref.read(interestsNotifierProvider.notifier);
    final selectedCount = notifier.selected.length;
    final progress = interests.isEmpty ? 0.0 : selectedCount / interests.length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- barra de progreso ----
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFE2E4EC),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF006FFD),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // ---- título ----
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Personalise your\nexperience',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1D2E),
                  height: 1.3,
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Choose your interests.',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF7A7F9A),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ---- lista de intereses ----
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: interests.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, index) {
                  final interest = interests[index];
                  return InterestTile(
                    interest: interest,
                    onTap: () {
                      notifier.toggle(interest.id);
                      final selectedStates = notifier.selected
                          .map(
                            (item) => {
                              'id': item.id,
                              'name': item.name,
                              'isSelected': item.isSelected,
                            },
                          )
                          .toList();
                      debugPrint(
                        'Selected states: $selectedStates',
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // ---- botón Next ----
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: NextActionButton(
                onPressed: selectedCount > 0
                    ? () {
                        context.go(ProductsPage.routeName);
                      }
                    : null,
                backgroundColor: const Color(0xFF2D5BE3),
                disabledBackgroundColor: const Color(0xFFB0B8D8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
