
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:myneeds/AppTools/appColor.dart';
Widget buildDatePickerField(
  BuildContext context,
  String label,
  String ctrl
) {
  return Row(
    children: [
      Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.blue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Iconsax.calendar, color: AppColors.primary),
      ),
      const SizedBox(width: 5),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:  TextStyle(fontSize: 12.sp, color: AppColors.grey)),
          Text(ctrl.isEmpty ? "--/--/----" : ctrl,
              style: TextStyle(fontSize: 12.sp)),
        ],
      )
    ],
  );
}