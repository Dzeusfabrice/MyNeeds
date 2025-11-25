// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
// import 'package:myneeds/AppTools/appColor.dart';
// import 'package:myneeds/presentation/Income/controllers/income.controller.dart';

// Widget buildGraphPlaceholder() {
//   final controller = Get.find<IncomeController>();

//   return Obx(() {
//     final now = DateTime.now();

//     // Génère les 6 derniers mois
//     final months = List<DateTime>.generate(
//       6,
//       (i) => DateTime(now.year, now.month - (5 - i)),
//     );

//     // Somme totale des revenus par mois
//     final totals = months.map((m) {
//       final sum = controller.incomesList.fold<double>(0.0, (acc, income) {
//         final d = income.date;
//         if (d.year == m.year && d.month == m.month) {
//           return acc + (income.amount ?? 0.0);
//         }
//         return acc;
//       });
//       return sum;
//     }).toList();

//     final maxY = (totals.isEmpty ? 100.0 : totals.reduce((a, b) => a > b ? a : b)) * 1.2;
//     final labels = months.map((m) => DateFormat('MMM', 'fr_FR').format(m)).toList();

//     return Container(
//       height: 230,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Revenus (6 derniers mois)",
//             style: TextStyle(fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 12),
//           Expanded(
//             child: BarChart(
//               BarChartData(
//                 maxY: maxY,
//                 gridData: FlGridData(show: true, drawVerticalLine: false),
//                 borderData: FlBorderData(show: false),
//                 titlesData: FlTitlesData(
//                   leftTitles: AxisTitles(
//                     sideTitles: SideTitles(showTitles: true, reservedSize: 40),
//                   ),
//                   rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                   topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                   bottomTitles: AxisTitles(
//                     sideTitles: SideTitles(
//                       showTitles: true,
//                       getTitlesWidget: (value, meta) {
//                         final index = value.toInt();
//                         final text = (index >= 0 && index < labels.length) ? labels[index] : '';
//                         return SideTitleWidget(
//                           meta: meta,
//                           space: 6,
//                           child: Text(text, style: const TextStyle(fontSize: 12)),
//                         );
//                       },
//                       interval: 1,
//                     ),
//                   ),
//                 ),
//                 barGroups: List.generate(totals.length, (i) {
//                   return BarChartGroupData(
//                     x: i,
//                     barRods: [
//                       BarChartRodData(
//                         toY: totals[i],
//                         color: AppColors.primary,
//                         width: 18,
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                     ],
//                   );
//                 }),
//               ),
//               swapAnimationDuration: const Duration(milliseconds: 400),
//             ),
//           ),
//         ],
//       ),
//     );
//   });
// }
