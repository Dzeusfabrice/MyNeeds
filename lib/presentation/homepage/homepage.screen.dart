import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:myneeds/presentation/Budgets/budgetForm.dart';
import 'package:myneeds/presentation/homepage/controllers/homepage.controller.dart';

class HomepageScreen extends GetView<HomepageController> {
  const HomepageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomepageController());
    final theme = Theme.of(context);

    return Scaffold(
      extendBody: true,

      // ===== Corps principal =====
      body: Obx(() => controller.pages[controller.currentIndex.value]),

      // ===== Bouton principal =====
      // floatingActionButton: Container(
      //   decoration: BoxDecoration(
      //     shape: BoxShape.circle,
      //     boxShadow: [
      //       BoxShadow(
      //         color: Colors.orange.withOpacity(0.4),
      //         blurRadius: 12,
      //         spreadRadius: 2,
      //       ),
      //     ],
      //   ),
      //   child: FloatingActionButton(
      //     backgroundColor: Colors.orange,
      //     shape: const CircleBorder(),
      //     onPressed: () {
      //       Get.snackbar("Action", "Ajouter un besoin",
      //           snackPosition: SnackPosition.BOTTOM);
      //     },
      //     child: const Icon(Icons.add, size: 30, color: Colors.white),
      //   ),
      // ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // ===== Barre de navigation =====
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: 15,
            right: 15,
            top: 10,
            bottom: 5,
          ),
          child: Obx(
            () => GNav(
              gap: 10,
              padding: const EdgeInsets.all(12),
              backgroundColor: Colors.transparent,
              color: Colors.grey[500],
              activeColor: Colors.white,
              tabBackgroundColor: Colors.orange,
              tabBorderRadius: 20,
              selectedIndex: controller.currentIndex.value,
              onTabChange: controller.changePage,
              tabs: const [
                GButton(icon: Iconsax.task_square, text: "Besoins"),
                GButton(icon: Iconsax.flag, text: "Budgets"),
                GButton(icon: Iconsax.clock, text: "Historique"),
                GButton(icon: Iconsax.chart_2, text: "Stats"),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
