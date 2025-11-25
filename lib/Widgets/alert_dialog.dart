// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/Widgets/button.dart';

class MyDialog {
  static GlobalKey<FormState> emailKey = GlobalKey<FormState>();
  static void AlertErrorDialog(BuildContext context, String title, String msg) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          // icon: Icon(Icons.one_k),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_sharp,
                color: Colors.red,
                size: 26,
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.error_outline_sharp,
                color: Colors.red,
                size: 26,
              ),
            ],
          ),
          content: Text(
            msg,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.black),
          ),
          actions: [
            FButton(
              elevation: 0,
              height: 40,
              width: 80,
              color: AppColors.primary,
              textColor: Colors.white,
              child: const Text('Ok'),
              onPressed: () => Get.back(),
            ),
          ],
        );
      },
    );
  }

  static void AlertSuccesDialog(
      BuildContext context, String title, String msg) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                IconlyBroken.tickSquare,
                color: Colors.green,
                size: 26,
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                IconlyBroken.tickSquare,
                color: Colors.green,
                size: 26,
              ),
            ],
          ),
          content: Text(
            msg,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.black),
          ),
          actions: [
            FButton(
              height: 50,
              width: 80,
              color: AppColors.primary,
              textColor: Colors.white,
              child: const Text('Ok'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  static warning(
    BuildContext context,
    String title,
    String msg,
    VoidCallback onPressed,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                IconlyBroken.tickSquare,
                color: Colors.orange,
                size: 26,
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                IconlyBroken.tickSquare,
                color: Colors.orange,
                size: 26,
              ),
            ],
          ),
          content: Text(
            msg,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.black),
          ),
          actions: [
            FButton(
              height: 50,
              width: 80,
              color: AppColors.primary,
              textColor: Colors.white,
              onPressed: onPressed,
              child: const Text('Ok'),
            ),
          ],
        );
      },
    );
  }

  static dynamic({
    required String message,
    required VoidCallback? onpress,
    required Widget child,
    bool isDissimilable = true,
    String? title,
    VoidCallback? onCancelPress,
    bool showCancelButton = true,
    String cancelButtton = "Annuler",
    String labelButtom = "Confirmer",
    Color colorButtom = AppColors.green,
    Color colorCancelButtom = AppColors.red,
  }) {
    return showDialog(
      barrierDismissible: isDissimilable,
      context: Get.context!,
      builder: (context) => Scaffold(
        backgroundColor: Colors.white.withValues(alpha: 0.3),
        body: Center(
          child: Container(
            width: 350,
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.all(Radius.circular(25)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  const SizedBox(height: 15),
                  Visibility(
                    visible: title != null,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        title ?? "",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  child,
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Visibility(
                        visible: showCancelButton,
                        child: TextButton(
                          onPressed: onCancelPress,
                          child: Container(
                            padding: const EdgeInsets.only(left: 20, right: 20),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(10)),
                              color: colorCancelButtom,
                            ),
                            height: 40,
                            child: Text(
                              cancelButtton,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      FButton(
                        height: 40,
                        elevation: 0,
                        textSize: 15,
                        color: colorButtom,
                        text: labelButtom,
                        onPressed: onpress,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> showMyDialog({
    String? title,
    required String message,
    required DialogType type,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool isDismissible = true,
    bool showCancelButton = false,
    Color? backgroundColor,
    Color? cancelColors,
    double borderRadius = 24,
  }) async {
    final context = Get.context!;
    final theme = Theme.of(context);

    // Couleurs et icônes selon le type
    final (Color color, IconData icon) = switch (type) {
      DialogType.alert => (Colors.red, Iconsax.danger),
      DialogType.warning => (Colors.orange, Iconsax.warning_2),
      DialogType.info => (Colors.blue, Iconsax.info_circle),
      DialogType.success => (AppColors.green, Iconsax.tick_circle),
    };
    final iconAnimation = switch (type) {
      DialogType.alert => Tween(begin: 0.6, end: 1.2),
      DialogType.warning => Tween(begin: 0.6, end: 1.2),
      DialogType.info => Tween(begin: 0.6, end: 1.2),
      DialogType.success => Tween(begin: 0.6, end: 1.2),
    };

    await showDialog(
      context: context,
      barrierDismissible: isDismissible,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: backgroundColor ??
                AppColors.dialogColor,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 32,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icône avec fond arrondi
              TweenAnimationBuilder(
                tween: iconAnimation,
                duration: const Duration(milliseconds: 800),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Transform.rotate(
                      angle: type == DialogType.warning ? value * 0.1 : 0,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 32, color: color),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Titre
              if (title != null)
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    // color:ThemeController.isDark.value ? AppColors.white:AppColors.black ,
                  ),
                  textAlign: TextAlign.center,
                ),
              if (title != null) const SizedBox(height: 8),

              // Message
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                    // color: AppColors.white.withOpacity(0.8),
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  if (showCancelButton) ...[
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: theme.dividerColor),
                          backgroundColor: cancelColors ?? AppColors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          onCancel?.call();
                        },
                        child: Text(
                          cancelText ?? 'Annuler',
                          style: TextStyle(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: SizedBox(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: color,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          onConfirm?.call();
                        },
                        child: Text(confirmText ?? 'OK'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> showDinamycDialog({
    String? title,
    required String message,
    required DialogType type,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool isDismissible = true,
    bool showCancelButton = false,
    bool showAllButton = true,
    Color? backgroundColor,
    Color? cancelColors,
    double borderRadius = 24,
    Widget? child,
  }) async {
    final context = Get.context!;
    final theme = Theme.of(context);

    // Couleurs et icônes selon le type
    final (Color color, IconData icon) = switch (type) {
      DialogType.alert => (Colors.red, Iconsax.danger),
      DialogType.warning => (Colors.orange, Iconsax.warning_2),
      DialogType.info => (Colors.blue, Iconsax.info_circle),
      DialogType.success => (AppColors.green, Iconsax.tick_circle),
    };
    final iconAnimation = switch (type) {
      DialogType.alert => Tween(begin: 0.6, end: 1.2),
      DialogType.warning => Tween(begin: 0.6, end: 1.2),
      DialogType.info => Tween(begin: 0.6, end: 1.2),
      DialogType.success => Tween(begin: 0.6, end: 1.2),
    };

    await showDialog(
      context: context,
      barrierDismissible: isDismissible,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 32,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icône avec fond arrondi
              TweenAnimationBuilder(
                tween: iconAnimation,
                duration: const Duration(milliseconds: 800),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Transform.rotate(
                      angle: type == DialogType.warning ? value * 0.1 : 0,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 32, color: color),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Titre
              if (title != null)
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              if (title != null) const SizedBox(height: 8),

              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              child ?? const SizedBox(),
              if (showAllButton)
                Row(
                  children: [
                    if (showCancelButton) ...[
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: theme.dividerColor),
                            backgroundColor: cancelColors ?? AppColors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            onCancel?.call();
                          },
                          child: Text(
                            cancelText ?? 'Annuler',
                            style: TextStyle(
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                    Expanded(
                      child: SizedBox(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: color,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            onConfirm?.call();
                          },
                          child: Text(confirmText ?? 'OK'),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum DialogType {
  alert,
  warning,
  info,
  success,
}
