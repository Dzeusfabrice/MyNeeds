import 'package:hive/hive.dart';

part 'expense_model.g.dart';

@HiveType(typeId: 3)
class Expense extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String category; // Ex: "Transport", "Alimentation", etc.

  @HiveField(2)
  double amount;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  String budgetId; // Clé du budget concerné

  Expense({
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.budgetId,
  });
}
