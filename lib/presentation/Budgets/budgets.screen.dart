import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/AppTools/loader.dart';
import 'package:myneeds/Widgets/alert_dialog.dart';
import 'package:myneeds/Widgets/fetchdate.dart';
import 'package:myneeds/presentation/Budgets/budgetForm.dart';
import 'package:myneeds/presentation/Expenses/controllers/expenses.controller.dart';
import 'controllers/budgets.controller.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

class BudgetsScreen extends GetView<BudgetsController> {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(BudgetsController());
    return Scaffold(
      // appBar: AppBar(
      //   elevation: 0,
      //   centerTitle:true,
      //   title: const Text(
      //     "Budgets",
      //     style: TextStyle(fontWeight: FontWeight.w600,fontSize: 25),
      //   ),
      // ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),

        child: _buildSpeedDial(context),
      ),

      body: Obx(() {
         if (controller.isLoading.value) {
          return const AppLoading(message: "Chargement de vos budgets...");
        }

        return RefreshIndicator(
          onRefresh: controller.loadBudgets,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
        
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  decoration: BoxDecoration(
                    // color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Obx(() {
                    final start = DateFormat(
                      "dd MMM yyyy",
                      'fr_FR',
                    ).format(controller.startDate.value);
                    final end = DateFormat(
                      "dd MMM yyyy",
                      'fr_FR',
                    ).format(controller.endDate.value);
                    return Row(
                      children: [
                        Expanded(
                          child: buildDatePickerField(
                            context,
                            "Date début",
                            start,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: buildDatePickerField(context, "Date fin", end),
                        ),
                      ],
                    );
                    
                  }),
                ),
                Divider(height: 25,color: Colors.grey.withValues(alpha: 0.2),),
                const SizedBox(height: 5),
                _buildCurrentBudgetCard(context),
                const SizedBox(height: 25),
                _buildBudgetHistory(),
              ],
            ),
          ),
        );
      }),
    );
  }

  // 🧭 FAB SpeedDial
  Widget _buildSpeedDial(BuildContext context) {
    final active =
        controller.filteredBudgets.where((b) => !b.isArchived).firstOrNull;
    final bool canEdit =
        active != null &&
        DateTime.now().difference(active.createdAt).inHours <= 2;

    return SpeedDial(
      animatedIcon: AnimatedIcons.menu_close,
      animatedIconTheme: const IconThemeData(size: 22.0, color: Colors.white),

      backgroundColor: AppColors.primary,
      overlayOpacity: 0.1,
      spacing: 12,
      spaceBetweenChildren: 6,
      children: [
        if (controller.filteredBudgets.isEmpty)
          SpeedDialChild(
            child: const Icon(Iconsax.add, color: Colors.white),
            label: "Nouveau budget",
            backgroundColor: Colors.blue,
            onTap:
                () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25),
                    ),
                  ),
                  builder: (_) => const BudgetModalForm(),
                ),
          ),

        if (canEdit)
          SpeedDialChild(
            child: const Icon(Iconsax.edit, color: Colors.white),
            label: "Modifier budget actif",
            backgroundColor: Colors.indigo,
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                ),
                builder:
                    (_) => BudgetModalForm(
                      budget: active,
                      action: AddOrUpdate.update,
                    ),
              );
            },
          ),

        SpeedDialChild(
          child: const Icon(Iconsax.money_send, color: Colors.white),
          label: "Augmenter le budget",
          backgroundColor: Colors.teal,
          onTap: () => _showAddAmountModal(context),
        ),
      ],
    );
  }

  // 💰 Carte du budget actuel
  Widget _buildCurrentBudgetCard(BuildContext context) {
    
  ExpensesController expensesController = Get.put(ExpensesController());
    final percent = controller.spentPercent;
    final color =
        percent < 70
            ? Colors.greenAccent.withValues(alpha:0.3)
            : percent < 100
            ? Colors.orangeAccent.withValues(alpha:0.3)
            : Colors.redAccent.withValues(alpha:0.3);

    return Obx(() {
      return Container(
        padding: const EdgeInsets.all(23),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.blue, AppColors.primary.withOpacity(0.9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 4),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Budget en cours",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    // fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(Iconsax.wallet_1, color: Colors.white.withOpacity(0.7)),
              ],
            ),
            const SizedBox(height: 20),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 140,
                  height: 140,
                  child: CircularProgressIndicator(
                    value: percent / 100,
                    strokeWidth: 10,
                    color: color,
                    backgroundColor: Colors.white.withOpacity(0.15),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      "${percent.toStringAsFixed(0)}%",
                      style: const TextStyle(
                        fontSize: 30,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "utilisé",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:  Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildBudgetInfoRow(
                    Icons.savings_outlined,
                    "Total",
                    "${controller.currentBudget.value.toStringAsFixed(0)} FCFA",
                  ),
                   Divider(height: 12,color: Colors.white.withValues(alpha: 0.3),),
                  _buildBudgetInfoRow(
                    Icons.money_off,
                    "Dépensé",
                    "${controller.totalSpent.value.toStringAsFixed(0)} FCFA",
                  ),
                  Divider(height: 12,color: Colors.white.withValues(alpha: 0.3),),
                  _buildBudgetInfoRow(
                    Icons.account_balance_wallet_outlined,
                    "Restant",
                    "${controller.remaining.toStringAsFixed(0)} FCFA",
                  ),
                  Divider(height: 12,color: Colors.white.withValues(alpha: 0.3),),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildBudgetInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white70)),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  // ...existing code...
  Widget _buildBudgetHistory() {
    return Obx(() {
      // final budgets = controller.filteredBudgets;
      // final showArchives = controller.showArchives.value;
      final all = controller.filteredBudgets;
      final showArchives = controller.showArchives.value;
      final now = DateTime.now();
      // garder uniquement les budgets passés (endDate strictement avant aujourd'hui)
      final budgets =
          all.where((b) {
            final end = b.endDate;
            return end != null && end.isBefore(now);
          }).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Iconsax.activity, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                showArchives ? "Budgets archivés" : "Historique des budgets",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: controller.toggleArchiveView,
                icon: Icon(
                  showArchives ? Iconsax.refresh_left_square : Icons.archive,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const Divider(),
          if (budgets.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Center(
                child: Text(
                  showArchives
                      ? "Aucun budget archivé."
                      : "Aucun budget enregistré pour les mois passés.",
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: budgets.length,
              itemBuilder: (context, index) {
                final budget = budgets[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Iconsax.wallet_2,
                      color:
                          budget.isArchived ? Colors.grey : AppColors.primary,
                    ),
                    title: Text(
                      "${budget.amount.toStringAsFixed(0)} FCFA",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "${budget.title}\n${DateFormat("dd MMM yyyy").format(budget.startDate)} - ${DateFormat("dd MMM yyyy").format(budget.endDate)}",
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (val) {
                        if (val == 'archive') controller.archiveBudget(budget);
                        if (val == 'restore') controller.restoreBudget(budget);
                        if (val == 'delete') controller.deleteBudget(budget);
                      },
                      itemBuilder:
                          (context) => [
                            if (!budget.isArchived)
                              const PopupMenuItem(
                                value: 'archive',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.archive_outlined,
                                      color: Colors.blueGrey,
                                    ),
                                    SizedBox(width: 8),
                                    Text('Archiver'),
                                  ],
                                ),
                              ),
                            if (budget.isArchived)
                              const PopupMenuItem(
                                value: 'restore',
                                child: Row(
                                  children: [
                                    Icon(
                                      Iconsax.refresh_left_square,
                                      color: Colors.green,
                                    ),
                                    SizedBox(width: 8),
                                    Text('Restaurer'),
                                  ],
                                ),
                              ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Supprimer'),
                                ],
                              ),
                            ),
                          ],
                    ),
                  ),
                );
              },
            ),
        ],
      );
    });
  }

  // ...existing code...
  // ➕ Modal : ajouter un montant à un budget existant
  void _showAddAmountModal(BuildContext context) {
    final formKey = controller.formbudgetKey;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Augmenter le budget",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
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
                onPressed: () {
                  final active =
                      controller.filteredBudgets
                          .where((b) => !b.isArchived)
                          .firstOrNull;
                  if (active != null) {
                    controller.addToExistingBudget(active);
                  }
                },
                icon: const Icon(Iconsax.save_2, color: Colors.white),
                label: const Text(
                  "Enregistrer",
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
}
