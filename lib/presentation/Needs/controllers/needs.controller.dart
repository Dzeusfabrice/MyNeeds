import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/loading.dart';
import 'package:myneeds/Helpers/snackbar.dart';
import 'package:myneeds/Models/need_model.dart';

class NeedsController extends GetxController {
  late Box<Need> _needBox;

  final needsList = <Need>[].obs;
  final RxBool isLoading = false.obs;
  final formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController costController = TextEditingController();
  final RxString selectedPriority = 'Urgent'.obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;

  @override
  Future<void> onInit() async {
    super.onInit();
    _needBox = await Hive.openBox<Need>('needs');
    await loadNeeds();
  }

  /// Charger tous les besoins
  Future<void> loadNeeds() async {
    isLoading.value = true;
    needsList.assignAll(
      _needBox.values.toList()
        ..sort((a, b) => a.reminderDate.compareTo(b.reminderDate)),
    );
    isLoading.value = false;
  }

  /// Ajouter un besoin
  Future<void> addNeed() async {
    if (!formKey.currentState!.validate()) return;

    try {
      CustomLoading.show(message: "Ajout du besoin...");
      await Future.delayed(const Duration(seconds: 7));
      final newNeed = Need(
        
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        priority: selectedPriority.value,
        reminderDate: selectedDate.value,
        isDone: false,
        costEstimated: double.parse(costController.text),
      );

      await _needBox.add(newNeed);
      needsList.add(newNeed);

      CustomLoading.hide();
      SnackbarHelper.success("Succès", "Besoin ajouté avec succès !");
      resetForm();
      Get.back();
    } catch (e) {
      CustomLoading.hide();
      SnackbarHelper.error("Erreur", "Impossible d’ajouter le besoin : $e");
      print("nnnnnnnnnnnnnnnnnnnnbnnnnnnnnnnnnnnbn $e");
    }
  }

  // Future<void> editNeed(Need updatedNeed) async {
  //   try {
  //     CustomLoading.show(message: "Mise à jour du besoin...");
  //     await Future.delayed(const Duration(seconds: 7));
  //     // dynamic hiveKey;
  //     // for (final k in _needBox.keys) {
  //     //   final v = _needBox.get(k);
  //     //   if (v != null && v.id == updatedNeed.id) {
  //     //     hiveKey = k;
  //     //     break;
  //     //   }
  //     // }

  //     // if (hiveKey == null) {
  //     //   CustomLoading.hide();
  //     //   SnackbarHelper.error("Erreur", "Besoin introuvable.");
  //     //   return;
  //     // }

  //     await _needBox.put(hiveKey, updatedNeed);

  //     final idx = needsList.indexWhere((n) => n.id == updatedNeed.id);
  //     if (idx != -1) {
  //       needsList[idx] = updatedNeed;
  //     } else {
  //       needsList.add(updatedNeed);
  //     }

  //     needsList.refresh();
  //     CustomLoading.hide();
  //     Get.back();
  //     SnackbarHelper.success("Succès", "Besoin modifié avec succès !");
  //   } catch (e) {
  //     CustomLoading.hide();
  //     SnackbarHelper.error("Erreur", "Impossible de modifier le besoin : $e");
  //   }
  // }
 Future<void> editNeed(Need need, Need updatedNeed) async {
    try {
      CustomLoading.show(message: "Mise à jour du besoin...");
 await Future.delayed(const Duration(seconds: 7));
      need.title = updatedNeed.title;
      need.description = updatedNeed.description;
      need.priority = updatedNeed.priority;
      need.reminderDate = updatedNeed.reminderDate;
      need.costEstimated = updatedNeed.costEstimated;
      await need.save();

      needsList.refresh();
      CustomLoading.hide();
      resetForm();
      Get.back();
      SnackbarHelper.success("Succès", "Besoin modifié avec succès !");
    } catch (e) { 
      CustomLoading.hide();
      SnackbarHelper.error("Erreur", "Impossible de modifier le besoin : $e");
    }
  }
    Future<void> deleteNeed(Need need) async {
      CustomLoading.show(message: "Suppression du besoin...");
      await Future.delayed(const Duration(seconds: 7));
      await need.delete();
      needsList.remove(need);

      SnackbarHelper.success("Suppression", "Besoin supprimé avec succès");
      CustomLoading.hide();

  }
  void sortNeeds(String criteria) {
    switch (criteria) {
      case 'Priorité':
        needsList.sort(
          (a, b) => ['Très urgent', 'Urgent', 'Moins urgent']
              .indexOf(a.priority)
              .compareTo(
                ['Très urgent', 'Urgent', 'Moins urgent'].indexOf(b.priority),
              ),
        );
        break;
      case 'Date':
        needsList.sort((a, b) => a.reminderDate.compareTo(b.reminderDate));
        break;
      case 'Coût':
        needsList.sort(
          (a, b) => (b.costEstimated ?? 0.0).compareTo(a.costEstimated ?? 0.0),
        );
        break;
    }
    needsList.refresh();
  }

  double get totalEstimated =>
      needsList.fold(0.0, (sum, n) => sum + (n.costEstimated ?? 0.0));

  void resetForm() {
    titleController.clear();
    descriptionController.clear();
    costController.clear();
    selectedPriority.value = 'Urgent';
    selectedDate.value = DateTime.now();
  }
}
