import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:myneeds/AppTools/appColor.dart';

class ExpenseTips extends StatefulWidget {
  const ExpenseTips({Key? key}) : super(key: key);

  @override
  State<ExpenseTips> createState() => _ExpenseTipsState();
}

class _ExpenseTipsState extends State<ExpenseTips> {
  final List<String> tips = [
    "💡 Astuce : notez chaque dépense, même les plus petites !",
    "💡 Conseil : fixez une limite hebdomadaire pour vos sorties.",
    "💡 Rappel : économisez 10% de vos revenus chaque mois.",
    "💡 Astuce : évitez les achats impulsifs, réfléchissez 24h avant.",
  ];

  int currentTip = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      setState(() => currentTip = (currentTip + 1) % tips.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
      child: Container(
        key: ValueKey(currentTip),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          tips[currentTip],
          style: TextStyle(
            fontSize: 13.5.sp,
            color: AppColors.primary,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
