import 'package:hive/hive.dart';

part 'budget_model.g.dart'; // 🔥 nécessaire pour Hive

@HiveType(typeId: 0)
class Budget extends HiveObject {
  @HiveField(0)
  double amount; // 💰 Montant total du budget

  @HiveField(1)
  String month; // 📅 Mois du budget (ex: "Octobre 2025")

  @HiveField(2)
  DateTime createdAt; // 🕒 Date de création/enregistrement du budget

  @HiveField(3)
  String description; // Optionnel : petite note sur le budget

  Budget({
    required this.amount,
     this.month ="",
    required this.createdAt,
    this.description = "",
  });
}
