import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/presentation/Parametres/controllers/parametres.controller.dart';
import 'controllers/authentification.controller.dart';
import 'package:animate_do/animate_do.dart'; // 👈 ajoute ce package à ton pubspec.yaml

class AuthentificationScreen extends GetView<AuthentificationController> {
  const AuthentificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AuthentificationController());
    
    final paraController = Get.put(ParametresController());

    return Scaffold(
      body: Stack(
        children: [
          // 🌈 Dégradé + motifs circulaires
          Container(
            decoration:  BoxDecoration(
              gradient: LinearGradient(
                colors:paraController.darkMode.value ? [AppColors.backgroundDark, AppColors.backgroundDark.withValues(alpha:0.5)] : [AppColors.primary, AppColors.primary.withValues(alpha:0.5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(top: -100, right: -60, child: _buildCircle(200, Colors.white.withOpacity(0.08))),
          Positioned(bottom: -80, left: -50, child: _buildCircle(160, Colors.white.withOpacity(0.05))),
          Positioned(top: 120, left: 50, child: _buildCircle(40, Colors.white.withOpacity(0.1))),

          // 🌟 Contenu animé
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Obx(() {
                    final isFirst = controller.isFirstLaunch.value;

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FadeInDown(
                          duration: const Duration(milliseconds: 800),
                          child: Icon(Iconsax.user, size: 90, color: Colors.white.withOpacity(0.95)),
                        ),
                        const SizedBox(height: 25),

                        FadeInDown(
                          duration: const Duration(milliseconds: 900),
                          child: Text(
                            isFirst ? "Bienvenue 👋" : "Heureux de vous revoir !",
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        FadeInDown(
                          duration: const Duration(milliseconds: 1000),
                          child: Text(
                            isFirst
                                ? "Créez votre profil pour continuer"
                                : "Connectez-vous pour accéder à vos budgets",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),

                        // 📋 Carte du formulaire
                        FadeInUp(
                          duration: const Duration(milliseconds: 1000),
                          child: Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.4 ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                if (isFirst)
                                  _buildTextField(
                                    controller.nameController,
                                    "Prénom",
                                    Iconsax.user,
                                  ),
                                if (isFirst) const SizedBox(height: 15),

                                _buildTextField(
                                  controller.passwordController,
                                  "Mot de passe",
                                  Iconsax.lock,
                                  isPassword: true,
                                ),
                                const SizedBox(height: 25),

                                // 🔘 Bouton principal animé
                                ElasticIn(
                                  duration: const Duration(milliseconds: 1100),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                      ),
                                      onPressed: () => isFirst
                                          ? controller.register()
                                          : controller.login(),
                                      child: Text(
                                        isFirst ? "Créer mon profil" : "Se connecter",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),

                        // 🔄 Mode toggle
                        FadeInUp(
                          duration: const Duration(milliseconds: 1100),
                          child: GestureDetector(
                            onTap: controller.toggleMode,
                            child: Text(
                              isFirst
                                  ? "Déjà un compte ? Connectez-vous"
                                  : "Nouveau ? Créez un profil",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🎨 Cercle décoratif
  Widget _buildCircle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );

  // 🧾 Champ stylé
  Widget _buildTextField(TextEditingController controller, String label, IconData icon,
      {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        // fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
