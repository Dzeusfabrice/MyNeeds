import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'controllers/parametres.controller.dart';

class ParametresScreen extends GetView<ParametresController> {
  const ParametresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ParametresController>();

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors:
             controller.darkMode.value ? [AppColors.primary, AppColors.primary.withValues(alpha:0.5)]   : [AppColors.backgroundDark, AppColors.backgroundDark.withValues(alpha:0.5)],
       
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== HEADER =====
                Center(
                  child: Column(
                    children: [
                      const Icon(Iconsax.setting_2, size: 60, color: Colors.white),
                      const SizedBox(height: 10),
                      Text(
                        "Paramètres",
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // ===== SECTION APPARENCE =====
                _buildSection(
                  "Apparence",
                  [
                    Obx(() => _buildSwitch(
                          "Mode sombre",
                          "Activer le thème sombre",
                          controller.darkMode.value,
                          controller.toggleDarkMode,
                          Iconsax.moon,
                        )),
                    Obx(() => _buildDropdown(
                          "Langue",
                          controller.language.value,
                          ["Français", "Anglais"],
                          controller.changeLanguage,
                          Iconsax.global,
                        )),
                  ],
                ),

                // ===== NOTIFICATIONS =====
                _buildSection(
                  "Notifications",
                  [
                    Obx(() => _buildSwitch(
                          "Activer les rappels",
                          "Recevoir des alertes de dépenses",
                          controller.notificationsEnabled.value,
                          controller.toggleNotification,
                          Iconsax.notification,
                        )),
                  ],
                ),

                // ===== SAUVEGARDE =====
                _buildSection(
                  "Sauvegarde & Données",
                  [
                    Obx(() => _buildSwitch(
                          "Sauvegarde automatique",
                          "Synchroniser les données localement",
                          controller.autoBackup.value,
                          controller.toggleAutoBackup,
                          Iconsax.cloud_add,
                        )),
                    _buildNavTile(
                      "Confidentialité & sécurité",
                      Iconsax.lock,
                      () => Get.snackbar(
                        "Confidentialité",
                        "Cette fonctionnalité sera bientôt disponible 🔒",
                        backgroundColor: AppColors.primary.withOpacity(0.8),
                        colorText: Colors.white,
                      ),
                    ),
                  ],
                ),

                // ===== AUTRES =====
                _buildSection(
                  "À propos",
                  [
                    _buildNavTile(
                      "Aide & support",
                      Iconsax.message_question,
                      () => Get.snackbar(
                        "Support",
                        "Contactez-nous à support@myneeds.com 💬",
                        backgroundColor: AppColors.primary.withOpacity(0.8),
                        colorText: Colors.white,
                      ),
                    ),
                    _buildNavTile(
                      "À propos de MyNeeds",
                      Iconsax.info_circle,
                      () => Get.defaultDialog(
                        title: "À propos de MyNeeds",
                        middleText:
                            "💼 MyNeeds est une application de gestion personnelle des finances.\n\nVersion 1.0.0\n© 2025 MyNeeds App.",
                        confirm: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => Get.back(),
                          child: const Text("Fermer", style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // ===== DECONNEXION =====
                Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 14.h),
                      shadowColor: Colors.black.withOpacity(0.2),
                      elevation: 5,
                    ),
                    onPressed: controller.logout,
                    icon: const Icon(Iconsax.logout, color: Colors.white),
                    label: const Text(
                      "Déconnexion",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // === COMPOSANTS ===

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, )),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitch(String title, String subtitle, bool value,
      Function(bool) onChanged, IconData icon) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, color: AppColors.primary),
      activeColor: AppColors.primary,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Color.fromARGB(255, 243, 241, 241))),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildDropdown(String title, String value, List<String> items,
      Function(String?) onChanged, IconData icon) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildNavTile(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Iconsax.arrow_right_3),
      onTap: onTap,
    );
  }
}
