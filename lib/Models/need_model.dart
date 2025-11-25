import 'package:hive/hive.dart';
part 'need_model.g.dart'; // 🔥 nécessaire pour Hive

@HiveType(typeId: 1)
class Need  extends HiveObject {
  // @HiveField(0)
  // int id;

  @HiveField(0)
  String title;

  @HiveField(1)
  String description;

  @HiveField(2)
  String priority; // "haute", "moyenne", "basse"

  @HiveField(3)
  DateTime reminderDate;

  @HiveField(4)
  bool isDone;

  @HiveField(5)
  double? costEstimated; // <-- nouveau champ

  Need({
    // required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.reminderDate,
    this.isDone = false,
    this.costEstimated,
  });
}
