import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/presentation/homepage/homepage.screen.dart';


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<_OnboardPageData> pages = [
    _OnboardPageData(
      icon: Icons.list_alt,
      title: "Organise tes besoins",
      subtitle: "Ajoute tes besoins et définis leur priorité.",
    ),
    _OnboardPageData(
      icon: Icons.notifications_active,
      title: "Ne rate rien",
      subtitle: "Programme des rappels avec des notifications push.",
    ),
    _OnboardPageData(
      icon: Icons.check_circle,
      title: "Atteins tes objectifs",
      subtitle: "Visualise tes progrès en marquant les besoins comme faits.",
    ),
  ];

  void _finish() {
    Hive.box('settings').put('onboardingSeen', true);
    Get.offAll(() => HomepageScreen());
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // bouton "Passer"
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _finish,
                child: const Text("Passer"),
              ),
            ),
            // contenu des pages
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  final p = pages[index];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(p.icon, size: 120, color: AppColors.primary),
                      const SizedBox(height: 20),
                      Text(p.title,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(p.subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16)),
                      ),
                    ],
                  );
                },
              ),
            ),
            // indicateur
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                (i) => Container(
                  margin: const EdgeInsets.all(4),
                  width: _currentPage == i ? 16 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i
                        ? AppColors.primary
                        : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // boutons navigation
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          _controller.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut);
                        },
                        child: const Text("Précédent"),
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (isLast) {
                          _finish();
                        } else {
                          _controller.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut);
                        }
                      },
                      child: Text(isLast ? "Commencer" : "Suivant"),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _OnboardPageData {
  final IconData icon;
  final String title;
  final String subtitle;
  _OnboardPageData(
      {required this.icon, required this.title, required this.subtitle});
}
