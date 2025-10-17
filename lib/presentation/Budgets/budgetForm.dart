import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/presentation/Budgets/controllers/budgets.controller.dart';

class BudgetModalForm extends StatefulWidget {
  const BudgetModalForm({super.key});

  @override
  State<BudgetModalForm> createState() => _BudgetModalFormState();
}

class _BudgetModalFormState extends State<BudgetModalForm> {
  final BudgetsController controller = Get.put(BudgetsController());

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: controller.formKey,
        child: Wrap(
          runSpacing: 16,
          children: [
            const Center(
              child: Text(
                "Ajouter un Budget Mensuel",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            // 🟠 Montant
            TextFormField(
              controller: controller.amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Montant du budget",
                prefixIcon: Icon(Icons.monetization_on_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value!.isEmpty ? "Veuillez entrer un montant" : null,
            ),

            // 🟠 Sélection du mois
    //         DropdownButtonFormField<String>(
    //          value: controller.selectedMonth.value.isNotEmpty
    // ? controller.selectedMonth.value
    // : "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}",

    //           decoration: const InputDecoration(
    //             labelText: "Mois concerné",
    //             prefixIcon: Icon(Icons.calendar_month_outlined),
    //             border: OutlineInputBorder(),
    //           ),
    //           items: List.generate(12, (index) {
    //             final date = DateTime(DateTime.now().year, index + 1);
    //             final moisTexte =
    //                 "${controller.moisFrancais[date.month - 1]} ${date.year}";
    //             return DropdownMenuItem(
    //               value: moisTexte,
    //               child: Text(
    //                 moisTexte.capitalizeFirst!,
    //                 style: const TextStyle(fontSize: 16),
    //               ),
    //             );
    //           }),
    //           onChanged: (value) {
    //             setState(() {
    //               controller.selectedMonth.value = value ?? "";
    //             });
    //           },
    //           validator: (value) => value == null || value.isEmpty
    //               ? "Veuillez sélectionner un mois"
    //               : null,
    //         ),

            // 🟠 Description
            TextFormField(
              controller: controller.descriptionController,
              decoration: const InputDecoration(
                labelText: "Description (optionnel)",
                prefixIcon: Icon(Icons.note_alt_outlined),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),

            const SizedBox(height: 20),

            // 🟠 Bouton d’enregistrement
            ElevatedButton.icon(
              onPressed: controller.saveBudget,
              icon: const Icon(Icons.save),
              label: const Text("Enregistrer le budget"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
