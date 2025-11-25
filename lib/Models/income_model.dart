import 'package:hive/hive.dart';

part 'income_model.g.dart';
@HiveType(typeId: 2)
class Income extends HiveObject {
  @HiveField(0)
  String title; // ex: Salaire, prime, vente…

  @HiveField(1)
  double amount;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  String? description;

  @HiveField(4)
  String month; // pour filtrer par période ex: "Novembre 2025"

  @HiveField(5)
  bool isRecurring; // vrai si revenu régulier (mensuel)

  Income({
    required this.title,
    required this.amount,
    required this.date,
    this.description,
    required this.month,
    this.isRecurring = false,
  });
}
