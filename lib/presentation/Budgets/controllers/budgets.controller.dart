import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import 'package:myneeds/AppTools/loading.dart';
import 'package:myneeds/Helpers/snackbar.dart';
import 'package:myneeds/Models/income_model.dart';
import 'package:myneeds/Models/need_model.dart';
import 'package:myneeds/Models/budget_model.dart';
import 'package:myneeds/presentation/Expenses/controllers/expenses.controller.dart';

class BudgetsController extends GetxController {
  late Box<Budget> _budgetBox;
  late Box<Need> _needBox;
late Box<Income> _incomeBox;
  final budgetsList = <Budget>[].obs;
  final RxDouble currentBudget = 0.0.obs;
  final RxDouble totalSpent = 0.0.obs;
  final RxBool isLoading = false.obs;

  final Rxn<Budget> existingBudget = Rxn<Budget>();
  final formbudgetKey = GlobalKey<FormState>();

  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController titleController = TextEditingController();

  RxString selectedType = "Mensuel".obs; // Hebdomadaire / Mensuel / Personnalisé
  Rx<DateTime> startDate = DateTime.now().obs;
  Rx<DateTime> endDate = DateTime.now().add(const Duration(days: 30)).obs;

  final RxBool showArchives = false.obs;

  // 🔹 Liste filtrée selon le type et l'état
  List<Budget> get filteredBudgets {
    return budgetsList
        .where((b) => showArchives.value ? b.isArchived : !b.isArchived)
        .toList();
  }
  double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    final s = v.toString().trim();
    if (s.isEmpty) return 0.0;
    // accepte virgule ou point
    return double.tryParse(s.replaceAll(',', '.')) ?? 0.0;
  }
  @override
  Future<void> onInit() async {
    super.onInit();
    _budgetBox = await Hive.openBox<Budget>('budgets');
    _needBox = await Hive.openBox<Need>('needs');
    _incomeBox = await Hive.openBox<Income>('incomes');
    await loadBudgets();
     updateSpentFromExpenses();
     setInitialCurrentBudget();
  }
 
  // ===============================
  // 🔹 GESTION DU CHARGEMENT ET ARCHIVAGE
  // ===============================

void setInitialCurrentBudget() {
  if (budgetsList.isNotEmpty) {
    // Sélectionner le dernier ou un budget non archivé
    final activeBudget = budgetsList.lastWhere(
      (b) => !b.isArchived,
      orElse: () => budgetsList.last,
    );

    currentBudget.value = activeBudget.amount ?? 0.0;
    print("💰 Budget actif initialisé à ${currentBudget.value} FCFA");
  } else {
    currentBudget.value = 0.0;
    print("⚠️ Aucun budget trouvé");
  }
}
  Future<void> loadBudgets() async {
    isLoading.value = true;
    final list = _budgetBox.values.toList();
    // normaliser les montants lus (au cas où ils sont stockés en String)
    for (final b in list) {
      b.amount = _toDouble(b.amount);
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    budgetsList.assignAll(list);
    isLoading.value = false;
    updateSpentFromExpenses();
     setInitialCurrentBudget();
  }

  void toggleArchiveView() {
    showArchives.value = !showArchives.value;
  }

  void archiveBudget(Budget budget) async {
    budget.isArchived = true;
    await budget.save();
    budgetsList.refresh();
    SnackbarHelper.success("Succès", "Budget archivé avec succès !");
  }

  void restoreBudget(Budget budget) async {
    budget.isArchived = false;
    await budget.save();
    budgetsList.refresh();
    SnackbarHelper.success("Succès", "Budget restauré avec succès !");
  }

  void deleteBudget(Budget budget) async {
    await budget.delete();
    budgetsList.remove(budget);
    budgetsList.refresh();
    SnackbarHelper.success("Succès", "Budget supprimé avec succès !");
  }
double get totalIncomeForMonth {
  final now = DateTime.now();
  return _incomeBox.values
      .where((r) => r.date.month == now.month && r.date.year == now.year)
      .fold(0.0, (sum, r) => sum + r.amount);
}

  // ===============================
  // 🔹 AJOUTER UN BUDGET
  // ===============================
  Future<void> saveBudget() async {
    if (!formbudgetKey.currentState!.validate()) return;
    final totalIncome = totalIncomeForMonth;

  if (double.parse(amountController.text) > totalIncome) {
    SnackbarHelper.warning(
      "Attention",
      "Le budget que vous fixez dépasse vos revenus actuels.",
    );
    return;
  }
    isLoading.value = true;

    try {
      CustomLoading.show(message: "Création du budget...");

      await Future.delayed(const Duration(seconds: 4));

      final newBudget = Budget(
        title: titleController.text.trim(),
        amount: double.parse(amountController.text),
        description: descriptionController.text.trim(),
        type: selectedType.value,
        startDate: startDate.value,
        endDate: endDate.value,
        createdAt: DateTime.now(),
      );
//  currentBudget.v= double.parse(amountController.text);
      // Vérifie les chevauchements de période
      final overlap = _budgetBox.values.any((b) =>
          !b.isArchived &&
          !(newBudget.endDate.isBefore(b.startDate) ||
              newBudget.startDate.isAfter(b.endDate)));

      if (overlap) {
        CustomLoading.hide();
        SnackbarHelper.warning(
          "Attention",
          "Un budget existe déjà sur cette période.",
        );
        return;
      }
 
      await _budgetBox.add(newBudget);
      budgetsList.add(newBudget);
      budgetsList.refresh();
  // Mettre à jour le budget courant et recalculer le total dépensé pour la période
    currentBudget.value = _toDouble(newBudget.amount);
    await computeTotalSpentForPeriod(newBudget.startDate, newBudget.endDate);
      
      CustomLoading.hide();
      SnackbarHelper.success("Succès", "Budget créé avec succès !");
      resetForm();
      Get.back();
    } catch (e) {
      CustomLoading.hide();
      SnackbarHelper.error("Erreur", "Impossible de créer le budget : $e");
      print("Erreur lors de la création du budget : $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ===============================
  // 🔹 AJOUTER UN MONTANT À UN BUDGET EXISTANT
  // ===============================

  // ...existing code...
  Future<void> addToExistingBudget(Budget budget) async {
    if (!formbudgetKey.currentState!.validate()) return;

    final totalIncome = totalIncomeForMonth;
    final entered = _toDouble(amountController.text);

    if (entered > totalIncome) {
      SnackbarHelper.warning(
        "Attention",
        "Le montant que vous ajoutez dépasse vos revenus actuels.",
      );
      return;
    }

    isLoading.value = true;
    CustomLoading.show(message: "Mise à jour du budget...");

    try {
      // ajouter seulement le montant
      final current = _toDouble(budget.amount);
      budget.amount = current + entered;

      await budget.save();

      // rafraîchir la liste et l'état courant
      final idx = budgetsList.indexWhere((b) => b.key == budget.key);
      if (idx >= 0) budgetsList[idx] = budget;
      budgetsList.refresh();

      currentBudget.value = _toDouble(budget.amount);

    } catch (e) {
      SnackbarHelper.error("Erreur", "Impossible d’ajouter au budget : $e");
      rethrow;
    } finally {
      // s'assurer que le loader disparait toujours avant le snackbar / navigation
      try {
         CustomLoading.hide();
      } catch (_) {}
      isLoading.value = false;
    }

    // actions post-save (fermeture modal + message)
    Get.back();
    resetForm();
    SnackbarHelper.success(
      "Succès",
      "💰 ${entered.toStringAsFixed(0)} FCFA ajouté au budget.",
    );
  }
// ...existing code...

  // ===============================
  // 🔹 MODIFIER UN BUDGET EXISTANT
  // ===============================
  Future<void> editBudget(
    Budget budgetToEdit,
    double newAmount,
    String newDescription,
  ) async {
    isLoading.value = true;

    try {
      CustomLoading.show(message: "Mise à jour du budget...");
      await Future.delayed(const Duration(seconds: 1));

      budgetToEdit.amount = newAmount;
      budgetToEdit.description = newDescription.trim().isNotEmpty
          ? newDescription.trim()
          : budgetToEdit.description;
      budgetToEdit.createdAt = DateTime.now();

      await budgetToEdit.save();
      budgetsList.refresh();
      currentBudget.value = _toDouble(budgetToEdit.amount);
      await computeTotalSpentForPeriod(budgetToEdit.startDate, budgetToEdit.endDate);

      CustomLoading.hide();
      resetForm();
      Get.back();
      SnackbarHelper.success("Succès", "Budget mis à jour avec succès !");
    } catch (e) {
      CustomLoading.hide();
      SnackbarHelper.error("Erreur", "Impossible de modifier le budget : $e");
    } finally {
      isLoading.value = false;
    }
  }


  // ===============================
  // 🔹 CALCUL DU TOTAL DÉPENSÉ
  // ===============================
   Future<void> computeTotalSpentForPeriod(DateTime start, DateTime end) async {
    double sum = 0.0;
    for (final need in _needBox.values) {
      final dt = need.reminderDate;
      if (dt.isAfter(start.subtract(const Duration(days: 1))) &&
          dt.isBefore(end.add(const Duration(days: 1)))) {
        sum += _toDouble(need.costEstimated);
      }
    }
    totalSpent.value = sum;
  }

void updateSpentFromExpenses() {
  final expensesController = Get.find<ExpensesController>();
  totalSpent.value = expensesController.totalSpent.value;

  update();
}
double get remaining => (currentBudget.value - totalSpent.value);
double get spentPercent => currentBudget.value <= 0
    ? 0.0
    : ((totalSpent.value / currentBudget.value) * 100).clamp(0.0, 100.0);

  // ===============================
  // 🔹 RESET DU FORMULAIRE
  // ===============================
  void resetForm() {
    amountController.clear();
    descriptionController.clear();
    titleController.clear();
    startDate.value = DateTime.now();
    endDate.value = DateTime.now().add(const Duration(days: 30));
    selectedType.value = "Mensuel";
  }
}
