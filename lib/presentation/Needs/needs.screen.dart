import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:myneeds/Models/need_model.dart';
import 'package:myneeds/Widgets/need_widget.dart';
import 'package:myneeds/presentation/Needs/views/needsform.dart';

import 'controllers/needs.controller.dart';

import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/appColor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:myneeds/AppTools/appColor.dart';

class NeedsPage extends StatelessWidget {
  const NeedsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NeedsController());

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Mes besoins",
          style: TextStyle(fontWeight: FontWeight.bold,),
        ),
        centerTitle: false,
        // backgroundColor:AppColors.primary ,
        actions: [
            IconButton(
                  icon: const Icon(Iconsax.sort,),
                  onPressed:
                      () =>   _showSortOptions(context, controller),
                ),
        ],
      ),

      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(vertical: 68.0),
        child: SpeedDial(
          animatedIcon: AnimatedIcons.menu_close,
          animatedIconTheme: const IconThemeData(size: 22.0, color: Colors.white),
          backgroundColor: AppColors.primary,
          overlayOpacity: 0.4,
          spacing: 12,
          spaceBetweenChildren: 6,
          children: [
            SpeedDialChild(
              child: const Icon(Iconsax.add,color: AppColors.white,),
              label: "Ajouter un besoin",
              backgroundColor: Colors.blue,
              onTap: () {
                // Get.bottomSheet(
                //   const NeedsForm(action: NeedAction.add),
                //   isScrollControlled: true,
                //   shape: const RoundedRectangleBorder(
                //     borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                //   ),
                // );
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(25),
                      ),
                    ),
                    builder: (context) => const  NeedsForm(action: NeedAction.add),
                  );
              },
            ),
            SpeedDialChild(
              child: const Icon(Iconsax.sort,color: AppColors.white,),
              label: "Trier les besoins",
              backgroundColor: Colors.blue,
              onTap: () {
                _showSortOptions(context, controller);
              },
            ),
            SpeedDialChild(
              child: const Icon(Iconsax.trash,color: AppColors.white,),
              label: "Tout supprimer",
              backgroundColor: Colors.blue,
              onTap: () {
                _showDeleteAllDialog(context, controller);
              },
            ),
          ],
        ),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.needsList.isEmpty) {
          return const Center(
            child: Text(
              "Aucun besoin enregistré.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.needsList.length,
          itemBuilder: (context, index) {
            final need = controller.needsList[index];
            return buildNeedCard(need:need,context: context,controller: controller);
          },
        );
      }),
    );
  }

  // /// 🧱 Carte d'affichage des besoins
  // Widget _buildNeedCard( BuildContext context, NeedsController controller, Need need) {
  //   final color = switch (need.priority) {
  //     "Très Urgent" => Colors.redAccent,
  //     "Urgent" => Colors.orangeAccent,
  //     _ => Colors.green,
  //   };

  //   return Card(
  //     elevation: 4,
  //     margin: const EdgeInsets.symmetric(vertical: 8),
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  //     child: ListTile(
  //       leading: CircleAvatar(
  //         backgroundColor: color.withOpacity(0.15),
  //         child: Icon(Iconsax.flag, color: color),
  //       ),
  //       title: Text(
  //         need.title,
  //         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
  //       ),
  //       subtitle: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           if (need.description.isNotEmpty)
  //             Text(
  //               need.description,
  //               style: const TextStyle(fontSize: 13, color: Colors.black54),
  //             ),
  //           const SizedBox(height: 4),
  //           Text(
  //             "📅 ${DateFormat('dd MMM yyyy', 'fr_FR').format(need.reminderDate)}",
  //             style: const TextStyle(color: Colors.grey, fontSize: 12),
  //           ),
  //           Text(
  //             "💰 ${need.costEstimated!.toStringAsFixed(0)} FCFA",
  //             style: const TextStyle(
  //               color: Colors.indigo,
  //               fontWeight: FontWeight.w600,
  //             ),
  //           ),
  //            Container(
  //             // decoration: BoxDecoration(
  //             //   borderRadius: BorderRadius.all(Radius.circular(12))
  //             // ),
  //             color: color,
  //              child: Text(
  //               "${need.priority}",
  //               style: const TextStyle(
  //                 color: Colors.indigo,
  //                 fontWeight: FontWeight.w600,
  //               ),
  //                          ),
  //            ),
  //         ],
  //       ),
  //       trailing: PopupMenuButton<String>(
  //         onSelected: (value) {
  //           if (value == 'edit') {
              
  //                showModalBottomSheet(
  //                   context: context,
  //                   isScrollControlled: true,
  //                   shape: const RoundedRectangleBorder(
  //                     borderRadius: BorderRadius.vertical(
  //                       top: Radius.circular(25),
  //                     ),
  //                   ),
  //                   builder: (context) =>   NeedsForm(action: NeedAction.update,need: need,),
                  
  //             );
  //           } else if (value == 'delete') {
  //             controller.deleteNeed(need);
  //           }
  //         },
  //         itemBuilder: (context) => [
  //           const PopupMenuItem(
  //             value: 'edit',
  //             child: Row(
  //               children: [
  //                 Icon(Icons.edit, size: 18, color: Colors.blue),
  //                 SizedBox(width: 8),
  //                 Text("Modifier"),
  //               ],
  //             ),
  //           ),
  //           const PopupMenuItem(
  //             value: 'delete',
  //             child: Row(
  //               children: [
  //                 Icon(Icons.delete, size: 18, color: Colors.red),
  //                 SizedBox(width: 8),
  //                 Text("Supprimer"),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  /// 🔹 Affiche un dialogue pour choisir le tri
  void _showSortOptions(BuildContext context, NeedsController controller) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Trier les besoins par :",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Iconsax.flag),
              title: const Text("Priorité"),
              onTap: () {
                controller.sortNeeds('priorité');
                Get.back();
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.calendar),
              title: const Text("Date prévue"),
              onTap: () {
                controller.sortNeeds('date');
                Get.back();
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.money),
              title: const Text("Coût estimé"),
              onTap: () {
                controller.sortNeeds('coût');
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Dialogue de suppression totale
  void _showDeleteAllDialog(BuildContext context, NeedsController controller) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Supprimer tous les besoins ?"),
        content: const Text(
            "Cette action supprimera définitivement tous les besoins enregistrés."),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              // controller.clearAllNeeds();
              Get.back();
            },
            child: const Text("Supprimer tout"),
          ),
        ],
      ),
    );
  }
}

class NeedsScreen extends GetView<NeedsController> {
  const NeedsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes besoins'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'NeedsScreen is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
