import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/Models/expense_model.dart';
import 'package:myneeds/Models/budget_model.dart';
import 'package:myneeds/Helpers/snackbar.dart';
import 'package:myneeds/AppTools/loading.dart';
import 'package:myneeds/presentation/Budgets/controllers/budgets.controller.dart';

class ExpensesController extends GetxController {
  late Box<Expense> _expenseBox;
  late Box<Budget> _budgetBox;

  final expensesList = <Expense>[].obs;
  final RxDouble totalSpent = 0.0.obs;
  final RxDouble remaining = 0.0.obs;

  Rx<Budget?> activeBudget = Rx<Budget?>(null);

  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final categoryController = TextEditingController();
  final RxBool isLoading = false.obs;

  Rx<DateTime> selectedDate = DateTime.now().obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    _expenseBox = await Hive.openBox<Expense>('expenses');
    _budgetBox = await Hive.openBox<Budget>('budgets');
    _loadActiveBudget();
    _loadExpenses();
  }

  void _loadActiveBudget() {
    // Récupérer le budget le plus récent non archivé
    final budgets = _budgetBox.values.where((b) => !b.isArchived).toList();
    budgets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (budgets.isNotEmpty) {
      activeBudget.value = budgets.first;
      _updateTotals();
    }
  }

  void _loadExpenses() {
    if (activeBudget.value == null) return;
    expensesList.assignAll(
      _expenseBox.values
          .where((e) => e.budgetId == activeBudget.value!.key.toString())
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date)),
    );
    _updateTotals();
  }

  //   Future<void> addExpense(Expense expense) async {
  //     if (!formKey.currentState!.validate() || activeBudget.value == null) return;

  //     isLoading.value = true;
  // try{
  //    CustomLoading.show(message: "Ajout de la dépense...");
  //       await Future.delayed(const Duration(seconds: 4));

  //     final amount = double.parse(amountController.text);
  //     final newExpense = Expense(
  //       title: titleController.text.trim(),
  //       category: categoryController.text.trim(),
  //       amount: amount,
  //       date: selectedDate.value,
  //       budgetId: activeBudget.value!.key.toString(),
  //     );

  //   // 🔹 Calcul du total dépensé + la nouvelle dépense
  //   final newTotal = totalSpent.value + (expense.amount ?? 0);

  //   // 🔹 Vérification : est-ce qu’on dépasse le budget ?
  //   if (newTotal > budgetController.currentBudget.value)
  //     await _expenseBox.add(newExpense);
  //     expensesList.insert(0, newExpense);
  //  CustomLoading.hide();
  //     // Mise à jour du budget
  //     activeBudget.value!.amount -= amount;
  //     await activeBudget.value!.save();
  //     _updateTotals();
  //     SnackbarHelper.success("Succès", "Dépense ajoutée avec succès !");
  //     resetForm();
  //     Get.back();
  //     final budgetsController = Get.find<BudgetsController>();
  //   budgetsController.updateSpentFromExpenses();
  //     }catch (e){
  //         CustomLoading.hide();
  //       SnackbarHelper.error("Erreur", "Impossible d’ajouter la Dépense : $e");
  //     } finally {
  //       isLoading.value = false;
  //     }

  // }// ...existing code...
  Map<String, double> getExpenseByCategory() {
    final data = <String, double>{};
    for (var e in expensesList) {
      data[e.category] = (data[e.category] ?? 0) + e.amount;
    }
    return data;
  }

  Map<String, double> getMonthlyExpenses() {
    final data = <String, double>{};
    for (var e in expensesList) {
      final key = "${e.date.month}/${e.date.year}";
      data[key] = (data[key] ?? 0) + e.amount;
    }
    return data;
  }
Future<void> addExpense() async {
  print('➡️ Bouton Enregistrer cliqué');

  if (!formKey.currentState!.validate()) {
    print('❌ Formulaire invalide');
    return;
  }

  if (activeBudget.value == null) {
    print('❌ Aucun budget actif');
    SnackbarHelper.error("Erreur", "Aucun budget actif sélectionné !");
    return;
  }

  isLoading.value = true;
  CustomLoading.show(message: "Ajout de la dépense...");

  try {
    await Future.delayed(const Duration(seconds: 1));

    final amount = double.tryParse(amountController.text) ?? 0.0;
    if (amount <= 0) {
      CustomLoading.hide();
      SnackbarHelper.error("Erreur", "Montant invalide !");
      return;
    }

    final budgetsController = Get.find<BudgetsController>();
    final newTotal = totalSpent.value + amount;

    if (newTotal > budgetsController.currentBudget.value) {
      CustomLoading.hide();
      SnackbarHelper.error(
        "Limite dépassée",
        "Tu ne peux pas dépenser plus que ton budget (${budgetsController.currentBudget.value.toStringAsFixed(0)} FCFA).",
      );
      return;
    }

    final newExpense = Expense(
      title: titleController.text.trim(),
      category: categoryController.text.trim(),
      amount: amount,
      date: selectedDate.value ?? DateTime.now(),
      budgetId: activeBudget.value!.key.toString(),
    );

    await _expenseBox.add(newExpense);
    expensesList.insert(0, newExpense);

    totalSpent.value += amount;
    activeBudget.value!.amount -= amount;
    await activeBudget.value!.save();

    budgetsController.updateSpentFromExpenses();

    CustomLoading.hide();
    resetForm();
    Get.back();

    SnackbarHelper.success("Succès", "Dépense ajoutée avec succès !");
  } catch (e) {
    CustomLoading.hide();
    SnackbarHelper.error("Erreur", "Impossible d’ajouter la dépense : $e");
    print('💥 Erreur: $e');
  } finally {
    isLoading.value = false;
  }
}
  // ...existing code...

  void _updateTotals() {
    final total = expensesList.fold<double>(0, (sum, e) => sum + e.amount);
    totalSpent.value = total;
    remaining.value = (activeBudget.value?.amount ?? 0) - totalSpent.value;
  }

  void deleteExpense(Expense e) async {
    await e.delete();
    expensesList.remove(e);
    _updateTotals();
    SnackbarHelper.success("Supprimé", "Dépense supprimée !");
  }

  void resetForm() {
    titleController.clear();
    amountController.clear();
    categoryController.clear();
    selectedDate.value = DateTime.now();
  }
}
