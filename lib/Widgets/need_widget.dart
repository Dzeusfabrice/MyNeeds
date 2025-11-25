import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:myneeds/Models/need_model.dart';
import 'package:myneeds/presentation/Needs/controllers/needs.controller.dart';
import 'package:myneeds/presentation/Needs/views/needsform.dart';

Widget buildNeedCard({
  required Need need,
  //  VoidCallback? onEdit,
  //  VoidCallback? onDelete,
  required NeedsController controller,
  required BuildContext context,
}) {
  final priorityColor = switch (need.priority) {
    'Très urgent' => Colors.redAccent,
    'Urgent' => Colors.orangeAccent,
    _ => Colors.green,
  };

  return Card(
    elevation: 1,
    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== Ligne supérieure =====
          Row(
            // spacing: 22,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icône ou drapeau
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color:  AppColors.primary .withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Iconsax.alarm, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),

              // Titre et description
              Expanded(
                child: Column( 
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      need.title,
                      maxLines: 8,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        // color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              // Menu d’action (⋮)
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    showModalBottomSheet(
                      context: context!,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(25),
                        ),
                      ),
                      builder:
                          (context) =>
                              NeedsForm(action: NeedAction.update, need: need),
                    );
                  } else if (value == 'delete') {
                    controller!.deleteNeed(need);
                  }
                },
                itemBuilder:
                    (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Iconsax.edit, size: 18, color: Colors.blue),
                            SizedBox(width: 8),
                            Text("Modifier"),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Iconsax.trash, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text("Supprimer"),
                          ],
                        ),
                      ),
                    ],

                icon: const Icon(Icons.more_vert, color: Colors.grey),
              ),
            ],
          ),

          // const SizedBox(height: 10),

          // ===== Coût estimé =====
          // Row(
          // children: [
          // if (need.description.isNotEmpty)
          Text(
            need.description,
            softWrap: false,
            maxLines: 8,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),

          // ],
          // ),
         
          const SizedBox(height: 10),
   Divider(height: 10,color:AppColors.primary.withValues(alpha: 0.04) ,),
          // ===== Ligne du bas : Date & Priorité =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Iconsax.calendar, size: 15, color: Colors.grey),
                  const SizedBox(width: 5),
                  Text(
                    DateFormat('dd MMM yyyy', 'fr').format(need.reminderDate),
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Iconsax.money, size: 16, color: Colors.green),
                  const SizedBox(width: 6),
                  Text(
                    "${need.costEstimated?.toStringAsFixed(0) ?? '0'} FCFA",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: priorityColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: priorityColor, width: 0.7),
                ),
                child: Text(
                  need.priority,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: priorityColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
