import 'package:flutter/material.dart';

import '../../models/onboarding.dart';
// import '../auth/login_screen.dart';
// import 'onboarding_model.dart';
import '../auth/login_screen.dart';
import 'onboarding_page.dart';

class OnboardingPageView extends StatefulWidget {
  const OnboardingPageView({super.key});

  @override
  State<OnboardingPageView> createState() => _OnboardingPageViewState();
}

class _OnboardingPageViewState extends State<OnboardingPageView> {
  final PageController _controller = PageController();
  int pageIndex = 0;

  final pages = [
    OnboardPageModel(
      title: "Track Your Expenses Easily",
      subtitle: "See where your money goes and stay in control.",
      image: "assets/images/onboard1.png",
    ),
    OnboardPageModel(
      title: "Visualize Your Spending",
      subtitle: "Charts & categories help you analyze your habits.",
      image: "assets/images/onboard2.png",
    ),
    OnboardPageModel(
      title: "Set Budgets & Save More",
      subtitle: "Achieve financial goals with simple controls.",
      image: "assets/images/onboard3.png",
    ),
  ];

  void next() {
    if (pageIndex < pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => pageIndex = i),
                itemBuilder: (_, i) => OnboardingPage(data: pages[i]),
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(pages.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.all(4),
                  height: 8,
                  width: pageIndex == i ? 26 : 8,
                  decoration: BoxDecoration(
                    color: pageIndex == i
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).disabledColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              }),
            ),

            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GestureDetector(
                onTap: next,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    pageIndex == pages.length - 1 ? "Get Started" : "Next",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
