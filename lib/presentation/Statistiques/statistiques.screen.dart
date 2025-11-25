import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/presentation/Expenses/controllers/expenses.controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatistiquesScreen extends StatelessWidget {
  const StatistiquesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expensesController = Get.find<ExpensesController>();

    return Scaffold(
      // backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            
              const SizedBox(height: 15),
 const MonthlyEvolutionChart(),
              // ✅ Graphique circulaire des dépenses
             

              const SizedBox(height: 25),

              // ✅ Évolution mensuelle
              const ExpenseStatsChart(),

              const SizedBox(height: 30),

              // ✅ Message de synthèse
              _buildSummaryCard(expensesController),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ExpensesController controller) {
    final totalSpent = controller.totalSpent.value;
    final average = totalSpent / (controller.expensesList.isEmpty ? 1 : controller.expensesList.length);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha:0.3 ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Résumé global",
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.pie_chart,
                color: AppColors.primary,
                size: 40,
              ),
              const SizedBox(width: 8),
              Text(
                "Total dépensé : ${totalSpent.toStringAsFixed(0)} FCFA",
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.show_chart,
                color: AppColors.primary,
                size: 40,
              ),
              const SizedBox(width: 8),
              Text(
                "Dépense moyenne : ${average.toStringAsFixed(0)} FCFA",
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: const Text(
              "Gardez le cap sur vos objectifs !",
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

//
// =======================
// 🔸 Graphique circulaire
// =======================
class ExpenseStatsChart extends StatelessWidget {
  const ExpenseStatsChart({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExpensesController>();
    final total = controller.totalSpent.value;

    if (total <= 0) {
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(20),
        child: const Text(
          "Aucune donnée à afficher pour le moment",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final categories = controller.expensesList.fold<Map<String, double>>({}, (map, exp) {
      final key = exp.category ?? "Autres";
      map[key] = (map[key] ?? 0) + (exp.amount ?? 0);
      return map;
    });

    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.amber,
    ];

    final sections = categories.entries.toList();
    final pieSections = sections.asMap().entries.map((entry) {
      final i = entry.key;
      final cat = entry.value;
      final percent = ((cat.value / total) * 100).toStringAsFixed(1);
      return PieChartSectionData(
        color: colors[i % colors.length],
        value: cat.value,
        title: "$percent%",
        radius: 55,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "Répartition des dépenses",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ) ,const Divider(height: 10),
          const SizedBox(height: 10),
          SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                borderData: FlBorderData(show: false),
                sections: pieSections,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 15),
        Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: sections.asMap().entries.map((entry) {
    final i = entry.key;
    final cat = entry.value;
    final percent = ((cat.value / total) * 100).toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, right: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: colors[i % colors.length],
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "${cat.key} - $percent%",
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }).toList(),
),

        ],
      ),
    );
  }
}

//
// =======================
// 🔸 Graphique mensuel
// =======================
class MonthlyEvolutionChart extends StatelessWidget {
  const MonthlyEvolutionChart({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final expensesController = Get.find<ExpensesController>();
    final now = DateTime.now();

    final months = List.generate(6, (i) {
      final d = DateTime(now.year, now.month - (5 - i));
      final total = expensesController.expensesList.fold<double>(0, (sum, exp) {
        if (exp.date.year == d.year && exp.date.month == d.month) {
          return sum + (exp.amount ?? 0);
        }
        return sum;
      });
      return {'month': DateFormat('MMM', 'fr_FR').format(d), 'total': total};
    });

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              "Évolution mensuelle des dépenses",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const Divider(height: 18),
          const SizedBox(height: 18),
          SizedBox(
            height: 300,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 28),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= months.length) return const SizedBox();
                        return Text('${months[idx]['month']!}',
                            style: const TextStyle(fontSize: 11));
                      },
                    ),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
                barGroups: months.asMap().entries.map((e) {
                  final i = e.key;
                  final total = e.value['total'] as double;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: total,
                        width: 14,
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
