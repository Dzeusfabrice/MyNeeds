import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:myneeds/presentation/Expenses/controllers/expenses.controller.dart';
import 'package:myneeds/presentation/Income/controllers/income.controller.dart';
import 'package:myneeds/presentation/Parametres/parametres.screen.dart';
import 'package:myneeds/presentation/Statistiques/statistiques.screen.dart';

import 'controllers/profiles.controller.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:myneeds/AppTools/appColor.dart';

class ProfilesScreen extends GetView<ProfilesController> {
  const ProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ProfilesController());

    return Scaffold(
      // backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text(
          "Mon Profil",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        // backgroundColor: Colors.white,
        elevation: 0,
        // foregroundColor: Colors.black,
        actions: [
          IconButton(
            onPressed: () => Get.to(const ParametresScreen()),
            icon: const Icon(Iconsax.setting_2),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 🧍 Photo & infos principales
              _buildHeader(controller),
              const SizedBox(height: 20),

              // 📊 Statistiques mini
              // _buildStatsSection(),
              _buildRecentActivities(),
              const SizedBox(height: 25),

              // 🗂️ Informations personnelles
              _buildInfoSection(controller),
              const SizedBox(height: 25),

              // ✏️ Bouton modifier
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                  ),
                  onPressed: () {
                    showEditProfileDialog(context, controller);
                  },

                  icon: const Icon(Iconsax.edit, color: Colors.white),
                  label: const Text(
                    "Modifier le profil",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  void showEditProfileDialog(
    BuildContext context,
    ProfilesController controller,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text("Modifier le profil"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: controller.nameController,
                  decoration: const InputDecoration(labelText: "Nom complet"),
                ),
                TextField(
                  controller: controller.emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                ),
                TextField(
                  controller: controller.jobController,
                  decoration: const InputDecoration(labelText: "Profession"),
                ),
                TextField(
                  controller: controller.cityController,
                  decoration: const InputDecoration(labelText: "Ville"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text("Annuler"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => controller.saveProfile(),
              child: const Text(
                "Enregistrer",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  // === HEADER (photo + nom + email) ===
  Widget _buildHeader(ProfilesController controller) {
    final userBox = Hive.box('user');
    controller.name.value = userBox.get('name', defaultValue: 'Utilisateur');
    
    controller.job.value = userBox.get('job', defaultValue: 'Utilisateur');
    controller.email.value = userBox.get('email', defaultValue: 'Utilisateur');
    
    controller.city.value = userBox.get('city', defaultValue: 'Utilisateur');
    return Column(
      children: [
        Obx(
          () => CircleAvatar(
            radius: 55.r,
            backgroundImage: AssetImage(controller.avatar.value),
            // backgroundColor: Colors.grey[200],
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          return Text(
            controller.name.value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          );
        }),

        const SizedBox(height: 4),
        Obx(
          () => Text(
            controller.email.value,
            style: TextStyle(fontSize: 13.sp, color: Colors.grey[600]),
          ),
        ),
      ],
    );
  }

  // === INFORMATIONS PERSONNELLES ===
  Widget _buildInfoSection(ProfilesController controller) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        // color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoTile(Iconsax.briefcase, "Profession", controller.job.value),
          const Divider(),
          _buildInfoTile(Iconsax.location, "Ville", controller.city.value),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(value, style: const TextStyle(color: Colors.grey)),
    );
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
                  color: AppColors.primary.withValues(alpha: 0.04),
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
}
