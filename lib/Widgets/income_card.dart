import 'package:flutter/material.dart';
import 'package:myneeds/AppTools/appColor.dart';

class ActivityCard extends StatelessWidget {
  final Color borderColor;
  final String title;
  final String subtitle;
  final String dateText;
  final String trailingText;
  final IconData icon;
  final Color iconColor;

  const ActivityCard({
    super.key,
    required this.borderColor,
    required this.title,
    required this.subtitle,
    required this.dateText,
    required this.trailingText,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        // color: AppColors.white.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: borderColor, width: 4),
        ),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.05),
        //     blurRadius: 6,
        //     offset: const Offset(0, 3),
        //   ),
        // ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ligne Titre + Icon
            Row(
              children: [
                Icon(icon, color: iconColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Sous-titre
            Text(
              subtitle,
              style: const TextStyle(fontSize: 13,),
            ),

            const SizedBox(height: 10),

            // Ligne Date + montant/état
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateText,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  trailingText,
                  style: const TextStyle(
                    // fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.blue
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
