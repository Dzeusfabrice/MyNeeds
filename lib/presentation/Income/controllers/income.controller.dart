import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/loading.dart';
import 'package:myneeds/Helpers/snackbar.dart';
import 'package:myneeds/Models/income_model.dart';

class IncomeController extends GetxController {
  late Box<Income> _incomeBox;

  final incomesList = <Income>[].obs;
  final RxBool isLoading = false.obs;
  final formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  Rx<DateTime> selectedDate = DateTime.now().obs;
  RxString selectedMonth = "".obs;

  final Rxn<Income> existingIncome = Rxn<Income>();
  final RxDouble totalIncome = 0.0.obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    _incomeBox = await Hive.openBox<Income>('incomes');
    await loadIncomes();
  }

Map<String, double> getMonthlyIncomes() {
  final data = <String, double>{};
  for (var i in incomesList) {
    final key = "${i.date.month}/${i.date.year}";
    data[key] = (data[key] ?? 0) + i.amount;
  }
  return data;
}

  /// 🔹 Charger tous les revenus
  Future<void> loadIncomes() async {
    isLoading.value = true;
    incomesList.assignAll(
      _incomeBox.values.toList()..sort((a, b) => b.date.compareTo(a.date)),
    );
    computeTotalIncomeForMonth(DateTime.now());
    isLoading.value = false;
  }

  /// 🔹 Ajouter un nouveau revenu
  Future<void> addIncome() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      CustomLoading.show(message: "Enregistrement du revenu...");
      await Future.delayed(const Duration(seconds: 1));

      final month = DateFormat('MMMM yyyy', 'fr_FR').format(selectedDate.value);

      final newIncome = Income(
        title: titleController.text.trim(),
        amount: double.parse(amountController.text),
        date: selectedDate.value,
        month: month,
        description: descriptionController.text.trim(),
      );

      await _incomeBox.add(newIncome);
      incomesList.insert(0, newIncome);
      computeTotalIncomeForMonth(selectedDate.value);
      try {
        CustomLoading.hide();
      } catch (_) {}
     resetForm();
      Get.back();
      SnackbarHelper.success("Succès", "Revenu ajouté avec succès !");
    } catch (e) {
      try {
        CustomLoading.hide();
      } catch (_) {}
      print("Erreur lors de l'ajout du revenu : $e");
      SnackbarHelper.error("Erreur", "Impossible d’ajouter le revenu : $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 Modifier un revenu existant
  Future<void> editIncome(
    Income income,
    double newAmount,
    String newTitle,
    String newDesc,
    DateTime newDate,
  ) async {
    isLoading.value = true;
    try {
      CustomLoading.show(message: "Mise à jour du revenu...");
      await Future.delayed(const Duration(seconds: 1));

      final existing = _incomeBox.values.firstWhere((i) => i.key == income.key);
      if (existing == null) {
        CustomLoading.hide();
        SnackbarHelper.error("Erreur", "Le revenu sélectionné n’existe plus.");
        return;
      }

      existing.title = newTitle.trim();
      existing.amount = newAmount;
      existing.description = newDesc.trim();
      existing.date = newDate;
      existing.month = DateFormat('MMMM yyyy', 'fr_FR').format(newDate);
      await existing.save();

      final index = incomesList.indexWhere((i) => i.key == existing.key);
      if (index != -1) {
        incomesList[index] = existing;
        incomesList.refresh();
      }

      computeTotalIncomeForMonth(newDate);
      CustomLoading.hide();
      SnackbarHelper.success("Succès", "Revenu modifié avec succès !");
      Get.back();
      resetForm();
    } catch (e) {
      CustomLoading.hide();
      SnackbarHelper.error("Erreur", "Impossible de modifier le revenu : $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 Supprimer un revenu
  Future<void> deleteIncome(Income income) async {
    try {
      await income.delete();
      incomesList.remove(income);
      computeTotalIncomeForMonth(DateTime.now());
      SnackbarHelper.success("Succès", "Revenu supprimé avec succès !");
    } catch (e) {
      SnackbarHelper.error("Erreur", "Impossible de supprimer le revenu : $e");
    }
  }

  /// 🔹 Rechercher ou filtrer les revenus par mois
  List<Income> getIncomesByMonth(String month) {
    return incomesList.where((i) => i.month == month).toList();
  }

  /// 🔹 Calculer le total du mois courant
  void computeTotalIncomeForMonth(DateTime date) {
    final month = DateFormat('MMMM yyyy', 'fr_FR').format(date);
    final total = incomesList
        .where((i) => i.month == month)
        .fold(0.0, (sum, i) => sum + i.amount);
    totalIncome.value = total;
  }

  /// 🔹 Nettoyer le formulaire
  void resetForm() {
    titleController.clear();
    amountController.clear();
    descriptionController.clear();
    selectedDate.value = DateTime.now();
  }
}
