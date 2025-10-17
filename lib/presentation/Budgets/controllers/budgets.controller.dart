import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:myneeds/Models/Needs_model.dart';
import 'package:myneeds/Models/budget_model.dart';

class BudgetsController extends GetxController {
  late Box<Budget> _budgetBox;
  late Box<Need> _needBox;

  final budgetsList = <Budget>[].obs; // 🔹 Liste observable de tous les budgets
  final RxDouble currentBudget = 0.0.obs;
  final RxDouble totalSpent = 0.0.obs;
  final RxBool isLoading = false.obs;
  RxString selectedMonth = "".obs;
RxList<Budget> budget = <Budget>[].obs;
  final formKey = GlobalKey<FormState>();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
 Future<void> onInit() async {
    super.onInit();
    _budgetBox = await Hive.openBox<Budget>('budgets');
    _needBox = await Hive.openBox<Need>('needs');
    await loadForMonth(DateTime.now());
    await loadOldBudgets();
    setCurrentMonth();

  }


  Future<void> saveBudget() async {
    if (formKey.currentState!.validate()) {
      final box = await Hive.openBox<Budget>('budgets');
      final existing = await _getCurrentMonthBudget();

      if (existing != null) {
        // ➕ Ajouter au budget existant
        existing.amount += double.parse(amountController.text);
        existing.description = descriptionController.text.trim().isNotEmpty
            ? descriptionController.text.trim()
            : existing.description;
        existing.createdAt = DateTime.now();
        await existing.save();
        currentBudget.value = existing.amount;
      } else {
        // 🆕 Créer un nouveau budget pour le mois courant
        final now = DateTime.now();
        final budget = Budget(
          amount: double.parse(amountController.text),
          month: "${now.year}-${now.month.toString().padLeft(2, '0')}",
          createdAt: now,
          description: descriptionController.text.trim(),
        );
        await box.add(budget);
        currentBudget.value = budget.amount;
      }

      await loadOldBudgets();
      Get.back();
      Get.snackbar("Succès", "✅ Budget mis à jour avec succès !");
    }
  }

  /// Charge le budget et les dépenses du mois donné
  Future<void> loadForMonth(DateTime date) async {
    isLoading.value = true;
    final monthKey = "${date.year}-${date.month.toString().padLeft(2, '0')}";
    selectedMonth.value = monthKey;

    final Budget b = _budgetBox.values.firstWhere((x) => x.month == monthKey);
    currentBudget.value = b.amount ?? 0.0;

    await _computeTotalSpentForMonth(date);
    isLoading.value = false;
  }

  /// Charge les budgets des mois précédents
  Future<void> loadOldBudgets() async {
    budgetsList.clear();
    final now = DateTime.now();
    budgetsList.assignAll(
      _budgetBox.values.where((b) {
        final parts = b.month.split('-');
        if (parts.length != 2) return false;
        final y = int.parse(parts[0]);
        final m = int.parse(parts[1]);
        return (y < now.year) || (y == now.year && m < now.month);
      }).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    );
  }

  Future<Budget?> _getCurrentMonthBudget() async {
    final now = DateTime.now();
    final monthKey = "${now.year}-${now.month.toString().padLeft(2, '0')}";
    return _budgetBox.values.firstWhere((b) => b.month == monthKey);
  }

  Future<void> _computeTotalSpentForMonth(DateTime date) async {
    double sum = 0.0;
    for (final need in _needBox.values) {
      final dt = need.reminderDate;
      if (dt.year == date.year && dt.month == date.month) {
        sum += (need.costEstimated ?? 0.0);
      }
    }
    totalSpent.value = sum;
  }

  double get remaining => (currentBudget.value - totalSpent.value);
  double get spentPercent => currentBudget.value <= 0
      ? 0.0
      : ((totalSpent.value / currentBudget.value) * 100).clamp(0.0, 100.0);
final moisFrancais = [
  "janvier",
  "février",
  "mars",
  "avril",
  "mai",
  "juin",
  "juillet",
  "août",
  "septembre",
  "octobre",
  "novembre",
  "décembre"
].obs;


void setCurrentMonth() {
  final now = DateTime.now();
  selectedMonth.value =
      "${moisFrancais[now.month - 1]} ${now.year}"; // Ex: "octobre 2025"
}


 

  // 🔹 Charge tous les budgets enregistrés
  Future<void> loadBudgets() async {
    budgetsList.assignAll(_budgetBox.values.toList());
  }


  /// Définit ou met à jour le budget pour un mois donné
  Future<void> setBudgetForMonth(DateTime date, double amount, {String description = ""}) async {
    final String monthKey = "${date.year}-${date.month.toString().padLeft(2, '0')}";

    final Budget? existing = _budgetBox.values.where((b) => b.month == monthKey).firstOrNull;

    if (existing != null) {
      existing.amount = amount;
      existing.description = description;
      existing.createdAt = DateTime.now();
      await existing.save();
    } else {
      final newBudget = Budget(
        amount: amount,
        month: monthKey,
        createdAt: DateTime.now(),
        description: description,
      );
      await _budgetBox.add(newBudget);
      budgetsList.add(newBudget);
    }

    currentBudget.value = amount;
    await _computeTotalSpentForMonth(date);
  }


  Future<void> deleteBudget(int index) async {
    final budget = budgetsList[index];
    await budget.delete();
    budgetsList.removeAt(index);
  }

  Future<void> refreshForCurrentMonth() async {
    await loadBudgets();
    await loadForMonth(DateTime.now());
  }
}
