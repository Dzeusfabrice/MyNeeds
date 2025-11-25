import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/Models/budget_model.dart';
import 'package:myneeds/presentation/Budgets/controllers/budgets.controller.dart';

enum AddOrUpdate { add, update }

class BudgetModalForm extends StatelessWidget {
  final Budget? budget;
  final AddOrUpdate action;

  const BudgetModalForm({
    Key? key,
    this.budget,
    this.action = AddOrUpdate.add,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BudgetsController>();

    // Pré-remplir les champs si on édite un budget
    if (budget != null) {
      controller.amountController.text = budget!.amount.toString();
      controller.descriptionController.text = budget!.description;
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 16,
        right: 16,
      ),
      child: Form(
        key: controller.formbudgetKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Barre décorative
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
                action == AddOrUpdate.add
                    ? "Créer un nouveau budget"
                    : "Modifier le budget",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),

              // --- Champ Montant ---
              TextFormField(
                controller: controller.amountController,
                decoration: InputDecoration(
                  labelText: "Montant du budget (FCFA)",
                  prefixIcon: const Icon(Iconsax.money),
                  filled: true,
                  fillColor: AppColors.primary.withValues(alpha: 0.02),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.indigo.withOpacity(0.3),
                      width: 1.2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value == null || value.isEmpty ? "Entrez un montant" : null,
              ),
              const SizedBox(height: 16),

              // --- Type de budget ---
              Obx(() {
                return DropdownButtonFormField<String>(
                  value: controller.selectedType.value,
                  decoration: const InputDecoration(
                    labelText: "Type de budget",
                    prefixIcon: Icon(Iconsax.calendar),
                  ),
                  items: ["Hebdomadaire", "Mensuel", "Personnalisé"]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => controller.selectedType.value = v!,
                );
              }),
              const SizedBox(height: 12),

              // --- Dates si "Personnalisé" ---
              Obx(() {
                if (controller.selectedType.value != "Personnalisé") {
                  return const SizedBox.shrink();
                }

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            icon: const Icon(Iconsax.calendar_1),
                            label: Text(
                              "Début : ${DateFormat.yMMMd('fr').format(controller.startDate.value)}",
                            ),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: controller.startDate.value,
                                firstDate: DateTime(2024),
                                lastDate: DateTime(2030),
                                locale: const Locale('fr', 'FR'),
                              );
                              if (picked != null) {
                                controller.startDate.value = picked;
                              }
                            },
                          ),
                        ),
                        Expanded(
                          child: TextButton.icon(
                            icon: const Icon(Iconsax.calendar_edit),
                            label: Text(
                              "Fin : ${DateFormat.yMMMd('fr').format(controller.endDate.value)}",
                            ),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: controller.endDate.value,
                                firstDate: controller.startDate.value,
                                lastDate: DateTime(2030),
                                locale: const Locale('fr', 'FR'),
                              );
                              if (picked != null) {
                                controller.endDate.value = picked;
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                );
              }),

              // --- Champ Description ---
              TextFormField(
                controller: controller.descriptionController,
                decoration: InputDecoration(
                  labelText: "Description (facultatif)",
                  prefixIcon: const Icon(Iconsax.text),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // --- Bouton d’action ---
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: controller.isLoading.value
                        ? null
                        : () {
                            if (controller.formbudgetKey.currentState!.validate()) {
                              if (action == AddOrUpdate.add) {
                                controller.saveBudget();
                              } else {
                                final newAmount = double.parse(
                                  controller.amountController.text,
                                );
                                final newDesc =
                                    controller.descriptionController.text;
                                controller.editBudget(
                                  budget!,
                                  newAmount,
                                  newDesc,
                                );
                              }
                            }
                          },
                    icon: controller.isLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Iconsax.save_2, color: Colors.white),
                    label: Text(
                      controller.isLoading.value
                          ? "En cours..."
                          : (action == AddOrUpdate.add
                              ? "Enregistrer"
                              : "Mettre à jour"),
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
