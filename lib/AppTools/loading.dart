import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:myneeds/AppTools/appColor.dart';

// import '..showcase.dart';
class CustomLoading {
  static bool _isDialogOpen = false;

  /// ✅ Affiche un loader global personnalisé
  static void show({String? message}) {
    if (_isDialogOpen) return;
    _isDialogOpen = true;

    Get.dialog(
      barrierDismissible: false,
      Center(
        child: Container(
          width: 240,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 28),
          decoration: BoxDecoration(
            color:  Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha:0.2),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SpinKitWaveSpinner(
                color: Colors.indigo,
                size: 80,
                trackColor: AppColors.blue,
                waveColor: AppColors.primary.withValues(alpha: 0.3),
              ),

              const SizedBox(height: 18),

              /// 💬 Message personnalisé
              Text(
                message ?? "Chargement...",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.normal,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((_) => _isDialogOpen = false);
  }

  /// ✅ Ferme le loader
  static void hide() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
      _isDialogOpen = false;
    }
  }
}
