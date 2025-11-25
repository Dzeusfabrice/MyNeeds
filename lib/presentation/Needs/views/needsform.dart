import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/Models/need_model.dart';
import 'package:myneeds/presentation/Needs/controllers/needs.controller.dart';

enum NeedAction { add, update }

class NeedsForm extends StatefulWidget {
  final NeedAction action;
  final Need? need;

  const NeedsForm({Key? key, this.action = NeedAction.add, this.need})
      : super(key: key);

  @override
  State<NeedsForm> createState() => _NeedsFormState();
}

class _NeedsFormState extends State<NeedsForm> {
  late final NeedsController controller;
  late final bool isEditing;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    controller = Get.find<NeedsController>();
    isEditing = widget.action == NeedAction.update;

    // initialiser une seule fois si édition
    if (isEditing && widget.need != null && !_initialized) {
      controller.titleController.text = widget.need!.title;
      controller.descriptionController.text = widget.need!.description;
      controller.costController.text =
          widget.need!.costEstimated?.toString() ?? '';
      controller.selectedPriority.value = widget.need!.priority;
      controller.selectedDate.value = widget.need!.reminderDate;
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final need = widget.need;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 5,
              width: 60,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Text(
              textAlign: TextAlign.center,
              isEditing ? "Modifier un besoin" : "Ajouter un besoin",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Titre
            TextFormField(
              controller: controller.titleController,
              decoration: InputDecoration(
                labelText: "Titre du besoin",
                prefixIcon: Icon(Iconsax.text),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.indigo.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? "Veuillez saisir un titre" : null,
            ),
            const SizedBox(height: 16),

            // 🔹 Description
            TextFormField(
              controller: controller.descriptionController,
              decoration: InputDecoration(
                labelText: "Description",
                prefixIcon: Icon(Iconsax.document),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.indigo.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // 🔹 Priorité
            Obx(() {
              return DropdownButtonFormField<String>(
                value: controller.selectedPriority.value,
                decoration: InputDecoration(
                  labelText: "Priorité",
                  prefixIcon: Icon(Iconsax.flag),
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.indigo.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: "Très urgent", child: Text("Très urgent ")),
                  DropdownMenuItem(value: "Urgent", child: Text("Urgent")),
                  DropdownMenuItem(value: "Moins urgent", child: Text("Moins urgent")),
                ],
                onChanged: (value) => controller.selectedPriority.value = value ?? controller.selectedPriority.value,
              );
            }),
            const SizedBox(height: 16),

            // 🔹 Date prévue
            Obx(() {
              return InkWell(
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: controller.selectedDate.value,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    locale: const Locale("fr", "FR"),
                  );
                  if (pickedDate != null) {
                    controller.selectedDate.value = pickedDate;
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: "Date prévue",
                    prefixIcon: Icon(Iconsax.calendar),
                    border: OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.indigo.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('dd MMMM yyyy', 'fr_FR')
                            .format(controller.selectedDate.value),
                      ),
                      const Icon(
                        Iconsax.edit,
                        color: Colors.indigo,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),

            // 🔹 Coût estimé
            TextFormField(
              controller: controller.costController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Coût estimé (FCFA)",
                prefixIcon: Icon(Iconsax.money),
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.indigo.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return "Entrez un coût";
                if (double.tryParse(value) == null) return "Valeur invalide";
                return null;
              },
            ),
            const SizedBox(height: 24),

            // 🔹 Bouton d’enregistrement
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Iconsax.save_2),
                label: Text(
                  isEditing ? "Mettre à jour" : "Enregistrer",
                  style: const TextStyle(fontSize: 16, color: AppColors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                ),
                onPressed: () {
                  if (controller.formKey.currentState!.validate()) {
                    if (isEditing && need != null) {
                      final updated = Need(
                        title: controller.titleController.text,
                        description: controller.descriptionController.text,
                        priority: controller.selectedPriority.value,
                        reminderDate: controller.selectedDate.value,
                        costEstimated:
                            double.parse(controller.costController.text),
                      );
                      // si ton controller attend (original, updated), adapte l'appel
                      controller.editNeed(need!, updated);
                    } else {
                      controller.addNeed();
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}