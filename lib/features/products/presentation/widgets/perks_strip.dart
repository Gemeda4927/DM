import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Three small trust badges shown under the banner.
class PerksStrip extends StatelessWidget {
  const PerksStrip({super.key});

  @override
  Widget build(BuildContext context) {
    Widget perk(IconData icon, String title, String sub) => Expanded(
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          perk(Icons.local_shipping_outlined, 'Fast delivery', 'Addis 1 day'),
          perk(Icons.verified_outlined, 'Genuine', '100% original'),
          perk(Icons.payments_outlined, 'Pay later', 'Cash / telebirr'),
        ],
      ),
    );
  }
}
