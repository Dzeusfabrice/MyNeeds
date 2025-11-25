import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:myneeds/presentation/Expenses/controllers/expenses.controller.dart';

class ExpensesScreen extends GetView<ExpensesController> {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ExpensesController());

    return Scaffold(
      // floatingActionButton: _buildAddButton(context),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddExpenseModal(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Iconsax.add_circle, color: Colors.white),
      ),
      body: Obx(() {
        if (controller.activeBudget.value == null) {
          return const Center(
            child: Text(
              "Aucun budget actif",
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryCard(controller),

              const SizedBox(height: 25),

              Text(
                "Tout mes dépenses",
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const Divider(height: 12),
              _buildExpensesList(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSummaryCard(ExpensesController controller) {
    return Obx(() {
      final total = controller.totalSpent.value.toStringAsFixed(0);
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
                    Color.fromARGB(255, 245, 168, 158),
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

            // ...existing code...
            // content
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
              child: Row(
                children: [
                  // left: totals and month (flexible)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Dépensé',
                          style: TextStyle(color: AppColors.white),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          "- $total FCFA",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 24.sp,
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
                              child: const Icon(
                                Iconsax.calendar,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                month,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),
                  // right: constrained column to avoid overflow
                  SizedBox(
                    width: 120,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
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
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // ...existing code...
          ],
        ),
      );
    });
  }

  Widget _buildExpensesList() {
    return Obx(() {
      if (controller.expensesList.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.only(top: 40),
            child: Text("Aucune dépense pour le moment."),
          ),
        );
      }

      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.expensesList.length,
        itemBuilder: (context, i) {
          final e = controller.expensesList[i];
          return Container(
              width: double.infinity,
              margin: EdgeInsets.symmetric(vertical: 6),
                // adapte la hauteur (ici équivalent au circle radius*2)
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha:0.03),
                    // width: 4,
                  ),
                ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: const Icon(
                  Iconsax.wallet_minus,
                  color: AppColors.primary,
                ),
              ),
              title: Text(
                e.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                "${e.category} • ${DateFormat('dd MMM yyyy', 'fr_FR').format(e.date)}",
                style: const TextStyle(color: Colors.grey),
              ),
              trailing: Text(
                "-${e.amount.toStringAsFixed(0)} FCFA",
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onLongPress: () => controller.deleteExpense(e),
            ),
          );
        },
      );
    });
  }

  Widget _buildAddButton(BuildContext context) {
    return SpeedDial(
      backgroundColor: AppColors.primary,
      animatedIcon: AnimatedIcons.add_event,
      spacing: 10,
      children: [
        SpeedDialChild(
          child: const Icon(Iconsax.add_circle, color: Colors.white),
          backgroundColor: AppColors.primary,
          label: "Ajouter une dépense",
          onTap: () => showAddExpenseModal(context),
        ),
      ],
    );
  }

  void showAddExpenseModal(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 20,
          left: 20,
          right: 20,
        ),
        decoration: const BoxDecoration(
          // color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Form(
          key: controller.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Nouvelle dépense",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.titleController,
                decoration: const InputDecoration(
                  labelText: "Titre",
                  prefixIcon: Icon(Iconsax.text),
                ),
                validator:
                    (v) => v == null || v.isEmpty ? "Entrez un titre" : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: controller.categoryController,
                decoration: const InputDecoration(
                  labelText: "Catégorie",
                  prefixIcon: Icon(Iconsax.category),
                ),
              ),
              const SizedBox(height: 10),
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
              const SizedBox(height: 20),
              ElevatedButton.icon(
              
                icon: const Icon(Iconsax.save_2, color: Colors.white),
                label: const Text(
                  "Enregistrer",
                  style: TextStyle(color: AppColors.white),
                ),
                  onPressed: () {
                   controller.addExpense();
                  print('object');
                },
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
}
