import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/AppTools/loader.dart';
import 'package:myneeds/Models/income_model.dart';
import 'package:myneeds/Widgets/income_card.dart';
// import 'package:myneeds/Widgets/income_graph.dart';
import 'package:myneeds/presentation/Income/controllers/income.controller.dart';

// import 'package:fl_chart/fl_chart.dart';
enum Stateform { add, edit }

class IncomeScreen extends GetView<IncomeController> {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(IncomeController());

    return Scaffold(
      // backgroundColor: const Color(0xFFF7F8FA),

      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddIncomeModal(context, Stateform.add),
        backgroundColor: AppColors.primary,
        child: const Icon(Iconsax.add_circle, color: Colors.white),
      ),

      body: RefreshIndicator(
        onRefresh: controller.loadIncomes,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryCard(controller),
              const SizedBox(height: 25),
              // buildGraphPlaceholder(),
              const SizedBox(height: 25),
              const Text(
                "Tout mes revenus",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
              const Divider(height: 12),
              const SizedBox(height: 12),

              Obx(() {
                if (controller.isLoading.value) {
                  return const AppLoading(
                    message: "Chargement de vos Revenus...",
                  );
                }

                final incomes = controller.incomesList;

                if (incomes.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        "Aucun revenu ajouté pour l’instant 💸",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: incomes.length,
                  itemBuilder: (context, i) {
                    final income = incomes[i];
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Stack(
                        children: [
                          // ActivityCard remplace la Card
                          ActivityCard(
                            borderColor: AppColors.primary,
                            title: income.title,
                            subtitle:
                                income.description != null &&
                                        income.description!.isNotEmpty
                                    ? income.description!
                                    : DateFormat(
                                      'dd MMM yyyy',
                                      'fr_FR',
                                    ).format(income.date),
                            dateText: DateFormat(
                              'dd MMM yyyy',
                              'fr_FR',
                            ).format(income.date),
                            trailingText:
                                "+${income.amount.toStringAsFixed(0)} FCFA",
                            icon: Iconsax.money,
                            iconColor: AppColors.primary,
                          ),

                          // Menu d'actions positionné en haut à droite (overlay)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Theme(
                              data: Theme.of(
                                context,
                              ).copyWith(cardColor: Colors.white),
                              child: PopupMenuButton<String>(
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showEditIncomeModal(context, income);
                                  } else if (value == 'delete') {
                                    controller.deleteIncome(income);
                                  }
                                },
                                itemBuilder:
                                    (ctx) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Iconsax.edit,
                                              color: Colors.blue,
                                            ),
                                            SizedBox(width: 8),
                                            Text('Modifier'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Iconsax.trash,
                                              color: Colors.red,
                                            ),
                                            SizedBox(width: 8),
                                            Text('Supprimer'),
                                          ],
                                        ),
                                      ),
                                    ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ...existing code...
  Widget _buildSummaryCard(IncomeController controller) {
    return Obx(() {
      final total = controller.totalIncome.value.toStringAsFixed(0);
      final month = DateFormat(
        'MMMM yyyy',
        'fr_FR',
      ).format(controller.selectedDate.value);

      return SizedBox(
        height: 160,
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color.fromARGB(255, 194, 230, 250),
                    Color(0xFF0A84FF),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            ),
            // decorative gloss / circles
            Positioned(
              right: -40,
              top: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: -30,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.03),
                ),
              ),
            ),

            // content
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
              child: Row(
                children: [
                  // left: totals and month
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Total revenu",
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        "$total FCFA",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 24,
                        ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: const [
                                Icon(
                                  Iconsax.calendar,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),

                          Text(
                            month,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                            // overflow: TextOverflow.ellipsis,
                          ),

                          // small chip-like indicator
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(width: 18),

                  // right: pseudo card details (masked number + logo)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // masked card number
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "****  ****  **** ",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            letterSpacing: 2,
                          ),
                        ),
                      ),

                      // issuer logo + holder
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // issuer (simple logo)
                          // Container(
                          //   width: 56,
                          //   height: 36,
                          //   decoration: BoxDecoration(
                          //     color: Colors.white.withOpacity(0.12),
                          //     borderRadius: BorderRadius.circular(8),
                          //   ),
                          // child: const Center(
                          //   child: Text(
                          //     "VISA",
                          //     style: TextStyle(
                          //       color: Colors.white,
                          //       fontWeight: FontWeight.bold,
                          //       letterSpacing: 1.2,
                          //     ),
                          //   ),
                          // ),
                          // ),
                          // const SizedBox(height: 8),
                          // Text(
                          //   "Utilisateur",
                          //   style: TextStyle(color: Colors.white70, fontSize: 12),
                          // ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // ...existing code...

  // === BottomSheet ajout revenu ===
  void _showAddIncomeModal(BuildContext context, Stateform stateform) {
    final controller = Get.find<IncomeController>();
    final formKey = controller.formKey;
    final isEditing = stateform == Stateform.edit;
    Income? income;
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        decoration: const BoxDecoration(
          // color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  // color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEditing ? "Modifier un revenu" : "Ajouter un revenu",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: controller.titleController,
                decoration: const InputDecoration(
                  labelText: "Titre du revenu",
                  prefixIcon: Icon(Iconsax.text),
                ),
                validator:
                    (v) => v == null || v.isEmpty ? "Entrez un titre" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller.amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Montant (FCFA)",
                  prefixIcon: Icon(Iconsax.money),
                ),
                validator:
                    (v) => v == null || v.isEmpty ? "Entrez un montant" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller.descriptionController,
                decoration: const InputDecoration(
                  labelText: "Description (optionnel)",
                  prefixIcon: Icon(Iconsax.note_1),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () {
                  if (isEditing) {
                    controller.editIncome(
                      controller.existingIncome.value!,
                      double.parse(controller.amountController.text),
                      controller.titleController.text,
                      controller.descriptionController.text,
                      controller.selectedDate.value,
                    );
                  } else {
                    controller.addIncome();
                  }
                },
                icon: Icon(
                  isEditing ? Iconsax.edit : Iconsax.save_2,
                  color: Colors.white,
                ),
                label: Text(
                  isEditing ? "Modifier" : "Enregistrer",
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  // === Modal modification ===
  void _showEditIncomeModal(BuildContext context, Income income) {
    final controller = Get.find<IncomeController>();
    controller.existingIncome.value = income;

    controller.titleController.text = income.title ?? '';
    controller.amountController.text = (income.amount ?? 0).toString();
    controller.descriptionController.text = income.description ?? '';
    controller.selectedDate.value = income.date ?? DateTime.now();

    _showAddIncomeModal(context, Stateform.edit);
  }
}
