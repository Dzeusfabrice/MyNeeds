import 'package:hive/hive.dart';

part 'budget_model.g.dart'; // 🔥 nécessaire pour Hive
@HiveType(typeId: 0)
class Budget extends HiveObject {
  @HiveField(0)
  double amount;

  @HiveField(1)
  double spent;

  @HiveField(2)
  String title;

  @HiveField(3)
  String description;

  @HiveField(4)
  DateTime startDate;

  @HiveField(5)
  DateTime endDate;

  @HiveField(6)
  String type; // "Hebdomadaire", "Mensuel", "Personnalisé"

  @HiveField(7)
  bool isArchived;

  @HiveField(8)
  DateTime createdAt;

  Budget({
    required this.amount,
    this.spent = 0.0,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.type = "Mensuel",
    this.description = "",
    this.isArchived = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

