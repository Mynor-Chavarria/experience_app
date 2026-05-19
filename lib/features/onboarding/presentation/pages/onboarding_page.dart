import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/onboarding_provider.dart';
import '../widgets/dot_indicator.dart';
import '../widgets/next_action_button.dart';
import 'interests_page.dart';

class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});

  static const routeName = '/onboarding';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pages = ref.watch(onboardingPagesProvider);
    final currentIndex = ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);
    final isLast = currentIndex == pages.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  children: [
                    // ---- imagen / ilustración ----
                    SizedBox(
                      height: 520,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 28),
                        decoration: const BoxDecoration(
                          color: Color(0xFFEAF2FF),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 64,
                            color: Color(0xFFB4DBFF),
                          ),
                        ),
                      ),
                    ),

                    // ---- indicador de puntos ----
                    DotIndicator(
                      totalDots: pages.length,
                      currentIndex: currentIndex,
                    ),

                    const SizedBox(height: 28),

                    // ---- texto ----
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pages[currentIndex].title,
                              textAlign: TextAlign.start,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1D2E),
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              pages[currentIndex].description,
                              textAlign: TextAlign.start,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF71727A),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 36),

                    // ---- botón Next ----
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: NextActionButton(
                        onPressed: () {
                          if (isLast) {
                            context.go(InterestsPage.routeName);
                          } else {
                            notifier.nextPage(pages.length);
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
