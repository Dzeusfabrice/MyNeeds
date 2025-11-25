import 'package:flutter/material.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:get/get.dart';

/// 🔹 Helper global pour afficher des SnackBars stylés
class SnackbarHelper {
  static void show({
    required String title,
    required String message,
    required ContentType type,
  }) {
    final context = Get.context;
    if (context == null) return;
 final topPadding = MediaQuery.of(context).viewPadding.top + 16;

    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(
    //     dismissDirection: DismissDirection.up,
    //     elevation: 0,
    //     behavior: SnackBarBehavior.floating,
    //     // margin: const EdgeInsets.all(16),
    //       margin: EdgeInsets.only(top: topPadding, left: 16, right: 16),
       
    //      padding: EdgeInsets.zero,
    //     backgroundColor: Colors.transparent,
    //     content: AwesomeSnackbarContent(
    //       title: title,
    //       message: message,
    //       contentType: type,
    //     ),
    //   ),
     Get.rawSnackbar(
      snackPosition: SnackPosition.TOP,
      snackStyle: SnackStyle.FLOATING,
      backgroundColor: Colors.transparent,
      margin: EdgeInsets.only(top: topPadding, left: 13, right: 13),
      borderRadius: 12,
      animationDuration: const Duration(milliseconds: 300),
      duration: const Duration(seconds: 7),
      // awesome_snackbar_content widget as the content
      messageText: AwesomeSnackbarContent(
        title: title,
        message: message,
        contentType: type,
      ),
    
    );
  }

  /// 🔸 Raccourcis pratiques
  static void success(String title, String message) {
    show(title: title, message: message, type: ContentType.success);
  }

  static void error(String title, String message) {
    show(title: title, message: message, type: ContentType.failure);
  }

  static void info(String title, String message) {
    show(title: title, message: message, type: ContentType.help);
  }

  static void warning(String title, String message) {
    show(title: title, message: message, type: ContentType.warning);
  }
}
