import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:hive/hive.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/Widgets/expense_slide.dart';
import 'package:myneeds/Widgets/slider.dart';
import 'package:myneeds/presentation/Authentification/controllers/authentification.controller.dart';
import 'package:myneeds/presentation/Budgets/controllers/budgets.controller.dart';
import 'package:myneeds/presentation/Expenses/controllers/expenses.controller.dart';
import 'package:myneeds/presentation/Income/controllers/income.controller.dart';
import 'package:myneeds/presentation/Needs/needs.screen.dart';
import 'package:myneeds/presentation/Parametres/parametres.screen.dart';
import 'package:myneeds/presentation/Profiles/profiles.screen.dart';
import 'package:myneeds/presentation/Statistiques/statistiques.screen.dart';
import 'package:myneeds/presentation/homepage/controllers/homepage.controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:async';

class HomepageScreen extends GetView<HomepageController> {
  const HomepageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(HomepageController());

    return Scaffold(
      extendBody: true,
      // backgroundColor: const Color(0xFFF8F9FE),
      drawer: _buildDrawer(context),

      // === CORPS PRINCIPAL ===
      body: SafeArea(
        child: Obx(() {
          final currentPage = controller.currentIndex.value;

          // ✅ Si la page actuelle est l'accueil → contenu scrollable
          if (currentPage == 0) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
        Text(
                          "Résumé rapide",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Divider(height: 10),
                        SizedBox(height: 15.h),
                        _buildQuickSummary(),
                        SizedBox(height: 15.h),
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: ImageSlider(),
                  ),

                  const SizedBox(height: 20),
                  SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                
                        Text(
                          "Progression du budget",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Divider(height: 10),
                        _buildBudgetProgress(),
                        SizedBox(height: 15.h),
                        Text(
                          "Activités récentes",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        _buildRecentActivities(),

                        _buildTipOfTheDay(),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          // ✅ Si c’est la page Dépenses → pas besoin de scroll global
          if (currentPage == 3) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
                  child: ExpenseTips(),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Builder(
                      builder: (ctx) {
                        final page = controller.pages[currentPage];
                        // Contrainte de hauteur pour éviter "infinite height" si la page contient un Scaffold
                        final available = MediaQuery.of(context).size.height;
                        return SizedBox(
                          width: double.infinity,
                          height:
                              available * 0.70, // ajuste (%) selon ton besoin
                          child: page,
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          }

          // ✅ Autres pages (Revenus, Budgets, Statistiques)
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Builder(
                    builder: (ctx) {
                      final page = controller.pages[currentPage];
                      // Contrainte de hauteur pour éviter "infinite height" si la page contient un Scaffold
                      final available = MediaQuery.of(context).size.height;
                      return SizedBox(
                        width: double.infinity,
                        height: available * 0.70, // ajuste (%) selon ton besoin
                        child: page,
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        }),
      ),

      // === BARRE DE NAVIGATION INFÉRIEURE ===
      bottomNavigationBar: _buildBottomNav(controller),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
      // decoration: BoxDecoration(
      //   color: Colors.white,
      //   boxShadow: [
      //     BoxShadow(
      //       // color: Colors.black.withOpacity(0.03),
      //       blurRadius: 8,
      //       offset: const Offset(0, 4),
      //     ),
      //   ],
      // ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Builder(
            builder:
                (context) => GestureDetector(
                  onTap: () => Scaffold.of(context).openDrawer(),
                  child: Container(
                     width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Iconsax.menu4, color: AppColors.primary),
                  ),
                ),
          ),
          Expanded(
            child: Obx(() {
              
  final userBox = Hive.box('user');
  final name = userBox.get('name', defaultValue: 'Utilisateur');
              final index = controller.currentIndex.value;
              String title;
              switch (index) {
                case 0:
                  title = "Bonjour, $name 👋";
                  break;
                case 1:
                  title = "Mes Revenus";
                  break;
                case 2:
                  title = " Mes Budgets";
                  break;
                case 3:
                  title = "Mes Dépenses";
                  break;
                default:
                  title = "Statistiques";
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      // color: Colors.black.withOpacity(0.8),
                    ),
                  ),
                  Text(
                    DateFormat('EEEE d MMMM', 'fr_FR').format(DateTime.now()),
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              );
            }),
          ),
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                // color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Iconsax.notification, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(HomepageController controller) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        // color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 5),
        child: Obx(
          () => GNav(
            gap: 10,
            padding: const EdgeInsets.all(12),
            backgroundColor: Colors.transparent,
            color: Colors.grey[500],
            activeColor: Colors.white,
            tabBackgroundColor: AppColors.primary,
            tabBorderRadius: 20,
            selectedIndex: controller.currentIndex.value,
            onTabChange: controller.changePage,
            tabs: [
              GButton(icon: Iconsax.home, text: "Accueil",textStyle: TextStyle(fontSize: 10.sp,color: AppColors.white)),
              GButton(icon: Iconsax.money_change, text: "Revenu",textStyle: TextStyle(fontSize: 10.sp,color: AppColors.white),),
              GButton(icon: Iconsax.task_square, text: "Budgets",textStyle: TextStyle(fontSize: 10.sp,color: AppColors.white),),
              GButton(icon: Iconsax.money_send, text: "Dépenses",textStyle: TextStyle(fontSize: 10.sp,color: AppColors.white),),
              GButton(icon: Iconsax.chart, text: "Stats",textStyle: TextStyle(fontSize: 10.sp,color: AppColors.white),),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _buildDrawer(BuildContext context) {
  //   return Drawer(
  //     width: 200,
  //     backgroundColor: AppColors.background.withValues(alpha: 0.8),
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.only(
  //         topRight: Radius.circular(25),
  //         bottomRight: Radius.circular(25),
  //       ),
  //     ),
  //     child: SafeArea(
  //       child: Column(
  //         children: [
  //           const SizedBox(height: 20),
  //           CircleAvatar(
  //             backgroundColor: AppColors.white,
  //             maxRadius: 78,
  //             backgroundImage: const AssetImage('assets/images/DGN_Finance.png'),
  //           ),
  //           const SizedBox(height: 10),
  //           const Divider(height: 40, thickness: 0.6),
  //           ListTile(
  //             leading: const Icon(Iconsax.user, color: AppColors.primary),
  //             title: const Text("Mon profil"),
  //             onTap: () {},
  //           ),
  //           ListTile(
  //             leading: const Icon(Iconsax.wallet_1, color: AppColors.primary),
  //             title: const Text("Mes besoins"),
  //             onTap: () => Get.to(() => const NeedsPage()),
  //           ),
  //           ListTile(
  //             leading: const Icon(Iconsax.chart, color: AppColors.primary),
  //             title: const Text("Statistiques"),
  //             onTap: () {},
  //           ),
  //           ListTile(
  //             leading: const Icon(Iconsax.setting_2, color: Colors.grey),
  //             title: const Text("Paramètres"),
  //             onTap: () {},
  //           ),
  //           ListTile(
  //             leading: const Icon(Iconsax.logout, color: Colors.redAccent),
  //             title: const Text("Déconnexion"),
  //             onTap: () {},
  //           ),
  //           const Spacer(),
  //           const Padding(
  //             padding: EdgeInsets.all(8.0),
  //             child: Text("MyNeeds v1.0.0",
  //                 style: TextStyle(color: Colors.grey, fontSize: 12)),
  //           )
  //         ],
  //       ),
  //     ),
  //   );
  // }

  /////////////////////////// barre verticale de navigation

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      width: 210.w,
      // backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                height:
                    110.w, // adapte la hauteur (ici équivalent au circle radius*2)
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.3),
                    width: 4,
                  ),
                ),
                clipBehavior: Clip.hardEdge,
                child: Image.asset(
                  'assets/images/iconApp.png',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),

              const Divider(height: 40, thickness: 0.6),
              _drawerItem(
                Iconsax.user,
                "Mon profil",
                () => Get.to(const ProfilesScreen()),
              ),
              _drawerItem(
                Iconsax.wallet_1,
                "Mes besoins",
                () => Get.to(const NeedsPage()),
              ),
              _drawerItem(
                Iconsax.chart,
                "Statistiques",
                () => Get.to(const StatistiquesScreen()),
              ),
              _drawerItem(
                Iconsax.setting_2,
                "Paramètres",
                () => Get.to(const ParametresScreen()),
              ),
              _drawerItem(Iconsax.logout, "Déconnexion", () async {
                final confirm = await Get.dialog<bool>(
                  AlertDialog(
                    title: const Text("Confirmation"),
                    content: const Text(
                      "Voulez-vous vraiment vous déconnecter ?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(result: false),
                        child: const Text("Annuler"),
                      ),
                      TextButton(
                        onPressed: () => Get.back(result: true),
                        child: const Text("Oui"),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  final authController = Get.put(AuthentificationController());
                  await authController.logout();
                }
              }),
              const Spacer(),
              const Divider(),
              Text(
                "DGN Finances v1.0.0",
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  //mon widget pour embellir ma barre de nav
  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: AppColors.primary),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              // color: Colors.black,
            ),
          ),
          onTap: onTap,
        ),
        const Divider(height: 2, thickness: 0.3),
      ],
    );
  }

  /////////////////////////////// mon widget pour resume rapide
  Widget _buildQuickSummary() {
    final incomeController = Get.put(IncomeController());
    final expensecontrolller = Get.put(ExpensesController());
    final budgetController = Get.put(BudgetsController());
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        // color: Colors.white.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              _summaryItem(
                Iconsax.trend_up,
                "Revenus",
                incomeController.totalIncome.value.toStringAsFixed(0),
                Colors.green,
              ),
              const SizedBox(height: 20),
              _summaryItem(
                Iconsax.trend_down,
                "Dépenses",
                budgetController.totalSpent.value.toStringAsFixed(0),
                Colors.redAccent,
              ),
            ],
          ),
          // const SizedBox(height: 20),
          Column(
            children: [
              _summaryItem(
                Iconsax.wallet_1,
                "Budget",
                "${budgetController.currentBudget.value.toStringAsFixed(0)}",
                Colors.indigo,
              ),

              const SizedBox(height: 20),
              _summaryItem(
                Iconsax.money_4,
                "Solde",
                "${budgetController.remaining.toStringAsFixed(0)}",
                AppColors.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(IconData icon, String label, String amount, Color color) {
    return Container(
      width: 142,
      // adapte la hauteur (ici équivalent au circle radius*2)
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
          // width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 2),
          Text(
            "$amount FCFA",
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 13.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetProgress() {
    final budgetController = Get.find<BudgetsController>();

    return Obx(() {
      final percent = budgetController.spentPercent; // lecture réactive
      final color =
          percent < 70
              ? Colors.greenAccent
              : percent < 100
              ? Colors.orangeAccent
              : Colors.redAccent;

      return Container(
        margin: const EdgeInsets.only(top: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          // color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: percent / 100,
                    strokeWidth: 8,
                    backgroundColor: Colors.grey.withOpacity(0.2),
                    color: color,
                  ),
                ),
                Text(
                  "${percent.toStringAsFixed(0)}%",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Progression du budget",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${percent.toStringAsFixed(0)}% de votre budget utilisé ce mois-ci.",
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildRecentActivities() {
    final expensesController = Get.find<ExpensesController>();
    final incomeController = Get.find<IncomeController>();

    final totalExpenses = expensesController.expensesList.length;
    final newExpenses =
        expensesController.expensesList
            .where(
              (e) => e.date.isAfter(
                DateTime.now().subtract(const Duration(days: 1)),
              ),
            )
            .length;

    final totalIncomes = incomeController.incomesList.length;
    final newIncomes =
        incomeController.incomesList
            .where(
              (i) => i.date.isAfter(
                DateTime.now().subtract(const Duration(days: 1)),
              ),
            )
            .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 20, thickness: 0.6),
        Row(
          children: [
            // 🔴 DÉPENSES
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  // color: AppColors.primary.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Iconsax.wallet_minus, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          "Dépenses",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            // color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "$totalExpenses enregistrées",
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "+$newExpenses récente(s)",
                      style: const TextStyle(
                        fontSize: 12,
                        // color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 🟢 REVENUS
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Iconsax.trend_up, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          "Revenus",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            // color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "$totalIncomes enregistrés",
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "+$newIncomes récent(s)",
                      style: const TextStyle(
                        fontSize: 12,
                        // color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTipOfTheDay() {
    return Container(
      margin: const EdgeInsets.only(top: 15, bottom: 25),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.buliding, color: AppColors.primary),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              "💡 Astuce du jour : Pense à noter tes dépenses dès qu’elles sont faites !",
              style: TextStyle( fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
