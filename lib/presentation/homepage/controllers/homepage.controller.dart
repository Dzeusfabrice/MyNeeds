import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myneeds/presentation/Budgets/budgets.screen.dart';
import 'package:myneeds/presentation/Expenses/expenses.screen.dart';
import 'package:myneeds/presentation/Income/income.screen.dart';
import 'package:myneeds/presentation/Needs/needs.screen.dart';
import 'package:myneeds/presentation/Statistiques/statistiques.screen.dart';
import 'package:myneeds/presentation/homepage/homepage.screen.dart';

class HomepageController extends GetxController {
  var currentIndex = 0.obs;

  final pages = [
    // NeedsPage(),
    HomepageScreen(),
   IncomeScreen(),
    BudgetsScreen(),
   ExpensesScreen(),
    
     StatistiquesScreen(),
  
  ];

  void changePage(int index) {
    currentIndex.value = index;
  }
}
