import 'package:hive/hive.dart';

part 'Needs_model.g.dart';

@HiveType(typeId: 0)
class Need {
  @HiveField(0)
  int id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String priority; // "haute", "moyenne", "basse"

  @HiveField(4)
  DateTime reminderDate;

  @HiveField(5)
  bool isDone;

  @HiveField(6)
  double? costEstimated; // <-- nouveau champ

  Need({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.reminderDate,
    this.isDone = false,
    this.costEstimated,
  });
}
