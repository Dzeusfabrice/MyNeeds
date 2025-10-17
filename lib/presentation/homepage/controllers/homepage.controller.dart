import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myneeds/presentation/Budgets/budgets.screen.dart';

class HomepageController extends GetxController {
  var currentIndex = 0.obs;

  final pages = [
    const Center(child: Text("📌 Besoins")),
    BudgetsScreen(),
    const Center(child: Text("🔔 Notifications")),
    const Center(child: Text("✅ Historique")),
    const Center(child: Text("📊 Statistiques")),
  ];

  void changePage(int index) {
    currentIndex.value = index;
  }
}
