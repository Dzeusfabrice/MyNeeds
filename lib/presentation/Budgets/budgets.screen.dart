import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/Models/budget_model.dart';
import 'package:myneeds/presentation/Budgets/budgetForm.dart';
import 'controllers/budgets.controller.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

class BudgetsScreen extends GetView<BudgetsController> {
  final Budget? budget;
  const BudgetsScreen({super.key,this.budget});

  @override
  Widget build(BuildContext context) {
    Get.put(BudgetsController());
    return Scaffold(
      // backgroundColor: Colors.indigo.shade50,
      appBar: AppBar(
        elevation: 0,
        title: const Text("Gestion du budget"),
        // backgroundColor: AppColors.orange,
        centerTitle: false,
         actions: [
           
            
              IconButton(
                icon: const Icon(Icons.search),
                onPressed:
                    () => '',
              ),
            ]
      ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.symmetric(vertical: 68.0),
          child: SpeedDial(
          animatedIcon: AnimatedIcons.menu_close,
          backgroundColor: Colors.indigo,
          overlayOpacity: 0.4,
          spacing: 12,
          spaceBetweenChildren: 6,
          children: [
            SpeedDialChild(
              child: const Icon(Icons.add),
              label: "Ajouter un budget",
              backgroundColor: Colors.green,
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                  ),
                  builder: (context) => const BudgetModalForm(),
                );
              },
            ),
            SpeedDialChild(
              child: const Icon(Icons.attach_money),
              label: "Compléter le budget du mois",
              backgroundColor: Colors.orange,
              onTap: () {
              _showBudgetModal(context);
              },
            ), 
            
            SpeedDialChild(
              child: const Icon(Icons.history),
              label: "Voir l’historique",
              backgroundColor: Colors.blue,
              onTap: () {
               _showBudgetModal(context);
              },
            ),
          ],
                ),
        ),
  // floatingActionButtonLocation: FloatingActionButtonLocation.miniStartTop, 
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildCurrentBudgetCard(context),
              const SizedBox(height: 20),
              _buildHistorySection(),
            ],
          ),
        );
      }),
      // floatingActionButton: Padding(
      //   padding: const EdgeInsets.symmetric(vertical: 69.0),
      //   child: FloatingActionButton.extended(
      //     onPressed: () {
      //       showModalBottomSheet(
      //   context: context,
      //   isScrollControlled: true,
      //   shape: const RoundedRectangleBorder(
      //     borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      //   ),
      //   builder: (context) => const BudgetModalForm(),
      //       );
      //     },
      //     isExtended: true,
      //     elevation: 4,
      //     icon: const Icon(Icons.add),
      //     label: const Text("Nouveau budget"),
      //   ),
      // ),

      
    );
  }
Widget _buildCurrentBudgetCard(BuildContext context) {
  return Obx(() {
    final percent = controller.spentPercent;
    final progressColor = percent < 70
        ? Colors.greenAccent
        : (percent < 100 ? Colors.orangeAccent : Colors.redAccent);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Budget de ${controller.selectedMonth.value}",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Icon(Icons.account_balance_wallet, color: Colors.white, size: 26),
            ],
          ),
          const SizedBox(height: 20),

          // --- Progress circle ---
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 140,
                child: CircularProgressIndicator(
                  value: percent / 100,
                  strokeWidth: 10,
                  color: progressColor,
                  backgroundColor: Colors.white.withOpacity(0.15),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "${percent.toStringAsFixed(1)}%",
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    "utilisé",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 25),

          // --- Budget details section ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _budgetInfoRow(
                  icon: Icons.savings_outlined,
                  label: "Budget total",
                  value:
                      "${controller.currentBudget.value.toStringAsFixed(0)} FCFA",
                ),
                const Divider(color: Colors.white24, height: 18),
                _budgetInfoRow(
                  icon: Icons.money_off_csred_rounded,
                  label: "Dépensé",
                  value:
                      "${controller.totalSpent.value.toStringAsFixed(0)} FCFA",
                ),
                const Divider(color: Colors.white24, height: 18),
                _budgetInfoRow(
                  icon: Icons.account_balance_wallet_outlined,
                  label: "Restant",
                  value: "${controller.remaining.toStringAsFixed(0)} FCFA",
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // --- Month info ---
          // Container(
          //   padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          //   decoration: BoxDecoration(
          //     color: Colors.white.withOpacity(0.2),
          //     borderRadius: BorderRadius.circular(30),
          //   ),
          //   child: Text(
          //     "📅 Mois : ${controller.selectedMonth.value}",
          //     style: const TextStyle(
          //       color: Colors.white,
          //       fontWeight: FontWeight.w500,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  });
}

Widget _budgetInfoRow({
  required IconData icon,
  required String label,
  required String value,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              )),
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
  );
}

  // === SECTION : Historique des anciens budgets ===
  Widget _buildHistorySection() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "📜 Historique des budgets précédents",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (controller.budgetsList.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Text("Aucun budget antérieur enregistré."),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.budgetsList.length,
              itemBuilder: (context, index) {
                final budget = controller.budgetsList[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const Icon(Icons.account_balance_wallet,
                        color: Colors.indigo),
                    title: Text(
                      "${budget.amount.toStringAsFixed(0)} FCFA",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "${budget.description.isNotEmpty ? budget.description : "Aucune description"}\n${budget.month}",
                      style: const TextStyle(fontSize: 13),
                    ),
                    trailing: Text(
                      DateFormat('dd MMM yyyy', 'fr')
                          .format(budget.createdAt),
                      style:
                          const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                );
              },
            ),
        ],
      );
    });
  }

  // === MODAL : ajout / complétion du budget ===
  void _showBudgetModal(BuildContext context) {
    final formKey = controller.formKey;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Ajouter / Compléter le budget",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Montant (FCFA)",
                  prefixIcon: const Icon(Icons.money),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Entrez un montant" : null,
              ),
              const SizedBox(height: 12),
             
              ElevatedButton.icon(
                onPressed: controller.saveBudget,
                icon: const Icon(Icons.save),
                label: const Text("Enregistrer"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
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


